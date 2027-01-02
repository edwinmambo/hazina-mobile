import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/core/utils/mpesa_sms_parser.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Polished Contribute & Actions screen:
/// - Multi-select published contribution pots (select 1, 2, or all active pots -> auto-sums KES!)
/// - Chama M-Pesa Collection Channel card (Send Money / Pochi / Till / Paybill + Copy + Dial *334#)
/// - Privacy-Safe M-Pesa SMS Auto-Parser (strips personal balances before parsing!)
/// - Split Payment Across Members in the Same Round (usable by BOTH normal Member and Treasurer!)
/// - Chair-published optional pots require explicit "Accept Pot" before contributing
class QuickActionsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuickActionsScreen> createState() => _QuickActionsScreenState();
}

class _QuickActionsScreenState extends ConsumerState<QuickActionsScreen> {
  final _mpesaAmtCtrl = TextEditingController(text: '1000');
  final _mpesaRefCtrl = TextEditingController();
  final _loanAmtCtrl = TextEditingController(text: '15000');
  final _loanTermCtrl = TextEditingController(text: '3');
  final _loanPurposeCtrl = TextEditingController();

  final _cashAmtCtrl = TextEditingController(text: '1000');
  final _cashRefCtrl = TextEditingController();

  final Set<String> _selectedRuleIds = <String>{};
  bool _initializedDefaultSelection = false;
  bool _isCustomMode = false;

  // Split contribution across multiple members in the same round
  bool _splitMode = false;
  final Map<String, TextEditingController> _splitControllers = {};
  final List<String> _splitMemberIds = [];

  String? _selectedCashRuleId;
  String? _selectedMemberId;
  String _selectedMethod = 'CASH';
  bool _showLoanForm = false;
  bool _showTreasurerForm = false;
  bool _busy = false;

  @override
  void dispose() {
    _mpesaAmtCtrl.dispose();
    _mpesaRefCtrl.dispose();
    _loanAmtCtrl.dispose();
    _loanTermCtrl.dispose();
    _loanPurposeCtrl.dispose();
    _cashAmtCtrl.dispose();
    _cashRefCtrl.dispose();
    for (final ctrl in _splitControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _notify(String title, {String? subtitle, bool isError = false}) {
    if (!mounted) return;
    HazinaIslandNotification.show(context, title: title, subtitle: subtitle, isError: isError);
  }

  void _recalculateSelectedTotal(List<RulePotItem> participatingRules) {
    final chosen = participatingRules.where((r) => _selectedRuleIds.contains(r.id)).toList();
    if (chosen.isEmpty) return;
    var sum = 0.0;
    for (final r in chosen) {
      sum += double.tryParse(r.amount) ?? 0;
    }
    _mpesaAmtCtrl.text = sum.toStringAsFixed(0);
  }

  void _togglePotSelection(RulePotItem rule, List<RulePotItem> participatingRules) {
    setState(() {
      _isCustomMode = false;
      if (_selectedRuleIds.contains(rule.id)) {
        if (_selectedRuleIds.length > 1) {
          _selectedRuleIds.remove(rule.id);
        }
      } else {
        _selectedRuleIds.add(rule.id);
      }
      _recalculateSelectedTotal(participatingRules);
    });
  }

  void _selectAllPots(List<RulePotItem> participatingRules) {
    setState(() {
      _isCustomMode = false;
      _selectedRuleIds
        ..clear()
        ..addAll(participatingRules.map((r) => r.id));
      _recalculateSelectedTotal(participatingRules);
    });
  }

  void _enableCustomContribution() {
    setState(() {
      _isCustomMode = true;
      _selectedRuleIds.clear();
      _mpesaAmtCtrl.clear();
    });
  }

  void _toggleSplitMode(bool enabled, MobileMembership active, List<MemberItem> members) {
    setState(() {
      _splitMode = enabled;
      if (enabled && _splitMemberIds.isEmpty) {
        // Never auto-pick a random peer — only pre-select the signed-in member so the user
        // picks exact members from the full Chama roster checklist below!
        if (members.any((m) => m.id == active.membershipId)) {
          _addSplitRow(active.membershipId, initialAmount: _mpesaAmtCtrl.text.trim());
        }
      }
    });
  }

  void _toggleSplitMemberSelection(String membershipId, bool selected) {
    setState(() {
      if (selected) {
        _addSplitRow(membershipId);
      } else {
        _splitMemberIds.remove(membershipId);
        _splitControllers.remove(membershipId)?.dispose();
      }
    });
  }

  void _addSplitRow(String membershipId, {String initialAmount = ''}) {
    if (_splitMemberIds.contains(membershipId)) return;
    _splitMemberIds.add(membershipId);
    _splitControllers[membershipId] = TextEditingController(text: initialAmount);
  }

  void _distributeTotalEqually() {
    if (_splitMemberIds.isEmpty) return;
    final total = double.tryParse(sanitizeMoneyInput(_mpesaAmtCtrl.text)) ?? 0;
    if (total <= 0) return;
    final each = (total / _splitMemberIds.length).toStringAsFixed(0);
    setState(() {
      for (final id in _splitMemberIds) {
        _splitControllers[id]?.text = each;
      }
    });
  }

  Future<void> _openPasteMpesaSmsSheet({required bool fillTreasurerForm}) async {
    final smsCtrl = TextEditingController();
    ParsedMpesaSms? parsed;
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad =
            MediaQuery.viewInsetsOf(sheetCtx).bottom + MediaQuery.paddingOf(sheetCtx).bottom + 24;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 6, 22, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paste M-Pesa Confirmation SMS',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shield_outlined, size: 18, color: colorScheme.primary),
                        const Gap(8),
                        Expanded(
                          child: Text(
                            'Privacy Guarantee: Your personal M-Pesa balance is automatically stripped and never read or stored.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(14),
                  TextField(
                    controller: smsCtrl,
                    maxLines: 4,
                    onChanged: (v) => setModalState(() => parsed = MpesaSmsParser.parse(v)),
                    decoration: const InputDecoration(
                      labelText: 'M-Pesa SMS Text',
                      hintText: 'e.g. SKM492ABCD Confirmed. Ksh2,000.00 sent to GRACE WANJIKU 0712345678...',
                    ),
                  ),
                  const Gap(10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final clip = await Clipboard.getData(Clipboard.kTextPlain);
                        final text = clip?.text ?? '';
                        if (text.trim().isEmpty) return;
                        smsCtrl.text = MpesaSmsParser.stripPersonalBalance(text);
                        setModalState(() => parsed = MpesaSmsParser.parse(text));
                      },
                      icon: const Icon(Icons.content_paste_rounded, size: 16),
                      label: const Text('Paste from Clipboard'),
                    ),
                  ),
                  if (parsed != null) ...[
                    const Gap(6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detected Transaction Only:',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            'Receipt: ${parsed!.receiptCode.isEmpty ? 'Not found' : parsed!.receiptCode}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Amount: ${formatKes(parsed!.amount)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (parsed!.counterpartyName != null)
                            Text('Party: ${parsed!.counterpartyName}'),
                          if (parsed!.hadPersonalBalanceStripped)
                            Text(
                              'Personal M-Pesa balance was stripped.',
                              style: TextStyle(fontSize: 11.5, color: colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const Gap(18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: parsed == null
                          ? null
                          : () {
                              final p = parsed!;
                              setState(() {
                                final cleanAmt = (double.tryParse(p.amount) ?? 0).toStringAsFixed(
                                  0,
                                );
                                if (fillTreasurerForm) {
                                  if (cleanAmt != '0') _cashAmtCtrl.text = cleanAmt;
                                  if (p.receiptCode.isNotEmpty) {
                                    _cashRefCtrl.text = p.receiptCode;
                                  }
                                  _selectedMethod = 'MPESA';
                                } else {
                                  if (cleanAmt != '0') _mpesaAmtCtrl.text = cleanAmt;
                                  if (p.receiptCode.isNotEmpty) {
                                    _mpesaRefCtrl.text = p.receiptCode;
                                  }
                                }
                              });
                              Navigator.of(sheetCtx).pop();
                              _notify(
                                'M-Pesa receipt auto-filled!',
                                subtitle:
                                    '${p.receiptCode.isNotEmpty ? '${p.receiptCode} · ' : ''}${formatKes(p.amount)}',
                              );
                            },
                      icon: const Icon(Icons.auto_fix_high_rounded),
                      label: const Text('Apply Transaction Details'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _acceptPublishedOptionalPot(String groupId, RulePotItem rule) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .toggleRuleOptIn(groupId: groupId, ruleId: rule.id, optIn: true);
      setState(() {
        _isCustomMode = false;
        _selectedRuleIds.add(rule.id);
      });
      _notify(
        'Accepted "${rule.name}"!',
        subtitle: 'You can now include it in your M-Pesa contributions',
      );
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not accept pot'), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitSplitContribution({
    required String groupId,
    required List<RulePotItem> selectedRules,
  }) async {
    final allocations = <Map<String, String>>[];
    for (final memId in _splitMemberIds) {
      final raw = _splitControllers[memId]?.text ?? '';
      final amt = sanitizeMoneyInput(raw);
      if (amt != '0.00') {
        allocations.add({'membershipId': memId, 'amount': amt});
      }
    }
    if (allocations.isEmpty) {
      _notify('Enter at least one KES split amount above 0', isError: true);
      return;
    }

    final singleRule = _isCustomMode ? null : selectedRules.firstOrNull;
    final category = singleRule == null
        ? 'MONTHLY_DUES'
        : (singleRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');

    setState(() => _busy = true);
    try {
      final res = await ref
          .read(chamaSetupRepositoryProvider)
          .submitSplitContribution(
            groupId: groupId,
            ruleId: singleRule?.id,
            category: category,
            externalRef: _mpesaRefCtrl.text.trim().isEmpty ? null : _mpesaRefCtrl.text.trim(),
            notes: 'Split across ${allocations.length} member(s) in current round',
            allocations: allocations,
          );
      _mpesaRefCtrl.clear();
      setState(() => _splitMode = false);
      _notify(
        'Split contribution posted!',
        subtitle:
            '${formatKes(res['totalAmount']?.toString() ?? '0.00')} across ${allocations.length} member(s)',
      );
    } on Object catch (e) {
      _notify(
        ChamaSetupRepository.extractError(e, 'Could not record split contribution'),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _payViaMpesa({
    required String groupId,
    required String membershipId,
    required String memberName,
    required List<RulePotItem> selectedRules,
  }) async {
    if (_splitMode) {
      await _submitSplitContribution(groupId: groupId, selectedRules: selectedRules);
      return;
    }

    final cleanedTotal = sanitizeMoneyInput(_mpesaAmtCtrl.text);
    if (cleanedTotal == '0.00') {
      _notify('Enter a valid KES amount to contribute', isError: true);
      return;
    }

    // If user pasted an M-Pesa Send Money receipt reference, record it directly via split endpoint (1 member)
    if (_mpesaRefCtrl.text.trim().isNotEmpty) {
      final singleRule = _isCustomMode ? null : selectedRules.firstOrNull;
      final category = singleRule == null
          ? 'MONTHLY_DUES'
          : (singleRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');
      setState(() => _busy = true);
      try {
        await ref
            .read(chamaSetupRepositoryProvider)
            .submitSplitContribution(
              groupId: groupId,
              ruleId: singleRule?.id,
              category: category,
              externalRef: _mpesaRefCtrl.text.trim(),
              allocations: [
                {'membershipId': membershipId, 'amount': cleanedTotal},
              ],
            );
        _mpesaRefCtrl.clear();
        _notify('M-Pesa receipt recorded!', subtitle: 'KES $cleanedTotal verified in ledger');
      } on Object catch (e) {
        _notify(
          ChamaSetupRepository.extractError(e, 'Could not save M-Pesa receipt'),
          isError: true,
        );
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }

    setState(() => _busy = true);
    try {
      if (!_isCustomMode && selectedRules.length > 1) {
        for (final rule in selectedRules) {
          final category = rule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES';
          await _submitOrQueueSingleContribution(
            groupId: groupId,
            membershipId: membershipId,
            memberName: memberName,
            amount: sanitizeMoneyInput(rule.amount),
            category: category,
            ruleId: rule.id,
          );
        }
        _notify(
          'Contributed to ${selectedRules.length} pots!',
          subtitle: 'Total KES $cleanedTotal posted via M-Pesa',
        );
      } else {
        final singleRule = _isCustomMode ? null : selectedRules.firstOrNull;
        final category = singleRule == null
            ? 'MONTHLY_DUES'
            : (singleRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');
        final queuedOffline = await _submitOrQueueSingleContribution(
          groupId: groupId,
          membershipId: membershipId,
          memberName: memberName,
          amount: cleanedTotal,
          category: category,
          ruleId: singleRule?.id,
        );
        _notify(
          queuedOffline
              ? 'Saved offline — will send automatically'
              : (singleRule != null
                    ? 'Paid into "${singleRule.name}"!'
                    : 'M-Pesa contribution posted!'),
          subtitle: 'KES $cleanedTotal',
        );
      }
    } on Object catch (e) {
      _notify(
        ChamaSetupRepository.extractError(e, 'Could not complete M-Pesa prompt'),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _submitOrQueueSingleContribution({
    required String groupId,
    required String membershipId,
    required String memberName,
    required String amount,
    required String category,
    String? ruleId,
  }) async {
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .promptSelfContribution(
            groupId: groupId,
            amount: amount,
            ruleId: ruleId,
            category: category,
          );
      return false;
    } on DioException catch (e) {
      final isOfflineErr =
          e.response == null ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout;
      if (!isOfflineErr) rethrow;
      await ref
          .read(syncControllerProvider.notifier)
          .queueManualContribution(
            groupId: groupId,
            membershipId: membershipId,
            memberName: memberName,
            amount: amount,
            category: category,
            ruleId: ruleId,
            paymentMethod: 'MPESA',
          );
      return true;
    }
  }

  Future<void> _requestLoan(String groupId) async {
    if (_loanPurposeCtrl.text.trim().isEmpty) {
      _notify('Enter loan purpose first', isError: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .requestLoan(
            groupId: groupId,
            principalAmount: _loanAmtCtrl.text.trim(),
            termMonths: int.tryParse(_loanTermCtrl.text.trim()) ?? 3,
            purpose: _loanPurposeCtrl.text.trim(),
          );
      _loanPurposeCtrl.clear();
      setState(() => _showLoanForm = false);
      _notify('Loan request sent!', subtitle: 'Awaiting Chairman review');
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Loan request failed'), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logOfflineContribution({
    required String groupId,
    required String memberId,
    required String memberName,
    RulePotItem? cashRule,
  }) async {
    final cleaned = sanitizeMoneyInput(_cashAmtCtrl.text);
    if (cleaned == '0.00') {
      _notify('Enter a valid KES amount', isError: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final category = cashRule == null
          ? 'MONTHLY_DUES'
          : (cashRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');
      await ref
          .read(syncControllerProvider.notifier)
          .queueManualContribution(
            groupId: groupId,
            membershipId: memberId,
            memberName: memberName,
            amount: cleaned,
            category: category,
            ruleId: cashRule?.id,
            paymentMethod: _selectedMethod,
            externalRef: _cashRefCtrl.text.trim().isEmpty ? null : _cashRefCtrl.text.trim(),
          );
      _cashRefCtrl.clear();
      _notify('Treasurer receipt recorded!', subtitle: '$memberName · KES $cleaned');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    if (active == null) {
      return const Center(child: Text('Select or set up a Chama first.'));
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final rules = ref.watch(groupRulesStreamProvider(active.groupId)).value ?? const [];
    final participatingRules = rules.where((r) => r.isMandatory || r.isParticipating).toList();
    final unacceptedOptionalRules = rules
        .where((r) => !r.isMandatory && !r.isParticipating && !r.isOptInLocked)
        .toList();

    _selectedRuleIds.removeWhere((id) => !participatingRules.any((r) => r.id == id));
    if (!_isCustomMode && _selectedRuleIds.isEmpty && participatingRules.isNotEmpty) {
      _selectedRuleIds.add(participatingRules.first.id);
      if (!_initializedDefaultSelection) {
        _initializedDefaultSelection = true;
        final amt = (double.tryParse(participatingRules.first.amount) ?? 1000).toStringAsFixed(0);
        _mpesaAmtCtrl.text = amt;
      }
    }

    final selectedRules = participatingRules.where((r) => _selectedRuleIds.contains(r.id)).toList();
    final isCustomSelected = _isCustomMode || participatingRules.isEmpty;

    final members = ref.watch(groupMembersStreamProvider(active.groupId)).value ?? const [];
    final effectiveMemberId =
        _selectedMemberId != null && members.any((m) => m.id == _selectedMemberId)
        ? _selectedMemberId!
        : (members.isNotEmpty ? members.first.id : active.membershipId);
    final effectiveMemberName = members
        .where((m) => m.id == effectiveMemberId)
        .map((m) => m.fullName)
        .fold<String>(auth.user?.fullName ?? 'Member', (_, el) => el);

    final effectiveCashRule =
        rules.where((r) => r.id == _selectedCashRuleId).firstOrNull ?? rules.firstOrNull;
    final canRecordTreasurerCash = active.isTreasurer || (active.isChair && members.length <= 1);
    final hasCollectionNumber = (active.collectionChannelNumber ?? '').trim().isNotEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 36),
      children: [
        // Chama M-Pesa Collection Channel Card (Send Money / Pochi / Till / Paybill)
        if (hasCollectionNumber) ...[
          HazinaFadeSlide(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 20,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                active.collectionChannelLabel,
                                style: textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                active.collectionChannelNumber!,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                              if ((active.collectionAccountRef ?? '').isNotEmpty)
                                Text(
                                  'Account: ${active.collectionAccountRef}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: active.collectionChannelNumber!),
                            );
                            _notify('Number copied!', subtitle: active.collectionChannelNumber);
                          },
                          icon: const Icon(Icons.copy_rounded, size: 15),
                          label: const Text('Copy Number'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                          onPressed: () => unawaited(HazinaExternalLauncher.dialMpesaMenu()),
                          icon: const Icon(Icons.dialpad_rounded, size: 15),
                          label: const Text('Open M-Pesa (*334#)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Gap(18),
        ],

        // Step 1: Multi-Select Published Contribution Pots
        HazinaFadeSlide(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '1. Select contribution pot(s)',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (participatingRules.length > 1)
                    TextButton(
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                      onPressed: () => _selectAllPots(participatingRules),
                      child: Text(
                        _selectedRuleIds.length == participatingRules.length
                            ? 'All ${participatingRules.length} selected'
                            : 'Select All (${participatingRules.length})',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
              Text(
                participatingRules.length > 1
                    ? 'Tap one or multiple pots published by your Chair to pay together.'
                    : 'Choose a published Chama pot below.',
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const Gap(14),
              for (final r in participatingRules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _StitchPotMultiSelectCard(
                    title: '${r.name} · ${formatKes(r.amount, currency: active.currency)}',
                    subtitle:
                        '${r.isMandatory ? 'Mandatory' : 'Accepted Optional'} · ${r.displayFrequency}',
                    selected: !isCustomSelected && _selectedRuleIds.contains(r.id),
                    onTap: () => _togglePotSelection(r, participatingRules),
                  ),
                ),
              _StitchPotMultiSelectCard(
                title: 'Custom Amount',
                subtitle: 'Contribute an open KES amount to general savings',
                selected: isCustomSelected,
                isRadioStyle: true,
                onTap: _enableCustomContribution,
              ),
            ],
          ),
        ),

        // Chair-published Optional Pots awaiting member acceptance
        if (unacceptedOptionalRules.isNotEmpty) ...[
          const Gap(18),
          HazinaFadeSlide(
            index: 2,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Optional Pots Published by Chair',
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(4),
                    Text(
                      'Accept an optional pot to join its schedule and contribute.',
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const Gap(12),
                    for (final opt in unacceptedOptionalRules)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${formatKes(opt.amount, currency: active.currency)} · ${opt.displayFrequency}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonal(
                              onPressed: _busy
                                  ? null
                                  : () =>
                                        unawaited(_acceptPublishedOptionalPot(active.groupId, opt)),
                              child: const Text('Accept Pot'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],

        const Gap(24),

        // Step 2: Confirm KES Amount + Paste M-Pesa SMS + Split Between Members
        HazinaFadeSlide(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Text(
                    '2. Confirm KES amount',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    onPressed: () => unawaited(_openPasteMpesaSmsSheet(fillTreasurerForm: false)),
                    icon: const Icon(Icons.sms_outlined, size: 16),
                    label: const Text('Paste M-Pesa SMS'),
                  ),
                ],
              ),
              const Gap(10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total amount to contribute',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Text(
                              active.currency,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Gap(10),
                            Expanded(
                              child: TextField(
                                controller: _mpesaAmtCtrl,
                                readOnly:
                                    !_splitMode && !isCustomSelected && selectedRules.length > 1,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                                decoration: const InputDecoration(
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                                  hintText: '0',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(12),
                      TextField(
                        controller: _mpesaRefCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'M-Pesa Receipt Code (optional for Send Money)',
                          hintText: 'Auto-filled when you paste M-Pesa SMS',
                        ),
                      ),
                      if (members.length > 1) ...[
                        const Gap(12),
                        Divider(height: 1, color: colorScheme.outlineVariant),
                        SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Split this payment across members (same round)',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'e.g. Sent KES 2,000 -> KES 1,000 for you + KES 1,000 for another member',
                            style: TextStyle(fontSize: 12),
                          ),
                          value: _splitMode,
                          onChanged: (v) => _toggleSplitMode(v, active, members),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          child: _splitMode
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Gap(8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Select Members (${_splitMemberIds.length} chosen)',
                                          style: textTheme.labelMedium?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (_splitMemberIds.length > 1)
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              visualDensity: VisualDensity.compact,
                                            ),
                                            onPressed: _distributeTotalEqually,
                                            child: const Text('Split Equally'),
                                          ),
                                      ],
                                    ),
                                    const Gap(6),
                                    Container(
                                      constraints: const BoxConstraints(maxHeight: 280),
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: colorScheme.outlineVariant),
                                      ),
                                      child: ListView.separated(
                                        shrinkWrap: true,
                                        itemCount: members.length,
                                        separatorBuilder: (_, _) =>
                                            Divider(height: 1, color: colorScheme.outlineVariant),
                                        itemBuilder: (_, idx) {
                                          final m = members[idx];
                                          final isSelected = _splitMemberIds.contains(m.id);
                                          final isSelf = m.id == active.membershipId;
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                            child: Row(
                                              children: [
                                                Checkbox(
                                                  value: isSelected,
                                                  onChanged: (v) =>
                                                      _toggleSplitMemberSelection(m.id, v ?? false),
                                                ),
                                                Expanded(
                                                  child: InkWell(
                                                    onTap: () => _toggleSplitMemberSelection(
                                                      m.id,
                                                      !isSelected,
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          isSelf
                                                              ? '${m.fullName} (You)'
                                                              : m.fullName,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(
                                                            fontWeight: FontWeight.w700,
                                                            fontSize: 13.5,
                                                          ),
                                                        ),
                                                        Text(
                                                          m.role,
                                                          style: TextStyle(
                                                            fontSize: 11.5,
                                                            color: colorScheme.onSurfaceVariant,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                if (isSelected) ...[
                                                  const Gap(8),
                                                  SizedBox(
                                                    width: 108,
                                                    child: TextField(
                                                      controller: _splitControllers[m.id],
                                                      keyboardType: TextInputType.number,
                                                      decoration: InputDecoration(
                                                        isDense: true,
                                                        labelText: active.currency,
                                                        hintText: '1000',
                                                        fillColor:
                                                            colorScheme.surfaceContainerLowest,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                      const Gap(14),
                      Divider(height: 1, color: colorScheme.outlineVariant),
                      const Gap(12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _mpesaRefCtrl.text.trim().isNotEmpty
                                ? 'Reconciling M-Pesa Ref'
                                : 'M-Pesa Prompt to',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _mpesaRefCtrl.text.trim().isNotEmpty
                                ? _mpesaRefCtrl.text.trim()
                                : (auth.user?.phone ?? '+254 7XX XXX XXX'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(20),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _payViaMpesa(
                            groupId: active.groupId,
                            membershipId: active.membershipId,
                            memberName: auth.user?.fullName ?? 'You',
                            selectedRules: selectedRules,
                          ),
                        ),
                  icon: Icon(
                    _splitMode ? Icons.call_split_rounded : Icons.send_to_mobile_rounded,
                    size: 21,
                  ),
                  label: Text(
                    _busy
                        ? 'Processing...'
                        : _splitMode
                        ? 'Record Split Payment (${_splitMemberIds.length} Members)'
                        : _mpesaRefCtrl.text.trim().isNotEmpty
                        ? 'Confirm M-Pesa Receipt'
                        : (!isCustomSelected && selectedRules.length > 1
                              ? 'Prompt M-Pesa (${selectedRules.length} Pots)'
                              : 'Prompt M-Pesa Payment'),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Progressive Extras (Loan Request when enabled, Treasurer Cash Desk)
        if (active.enableLoans || canRecordTreasurerCash) ...[
          const Gap(28),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const Gap(20),
        ],

        if (active.enableLoans)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Card(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _showLoanForm = !_showLoanForm),
                        child: Row(
                          children: [
                            Icon(Icons.request_quote_outlined, color: colorScheme.primary),
                            const Gap(10),
                            const Expanded(
                              child: Text(
                                'Request a Chama Loan',
                                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            Icon(
                              _showLoanForm ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                            ),
                          ],
                        ),
                      ),
                      if (_showLoanForm) ...[
                        const Gap(14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _loanAmtCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Principal (KES)'),
                              ),
                            ),
                            const Gap(10),
                            Expanded(
                              child: TextField(
                                controller: _loanTermCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Term (Months)'),
                              ),
                            ),
                          ],
                        ),
                        const Gap(10),
                        TextField(
                          controller: _loanPurposeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Purpose',
                            hintText: 'e.g. School fees / Business stock',
                          ),
                        ),
                        const Gap(14),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: _busy ? null : () => unawaited(_requestLoan(active.groupId)),
                            child: const Text('Submit Loan Request'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

        if (canRecordTreasurerCash)
          Card(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => setState(() => _showTreasurerForm = !_showTreasurerForm),
                      child: Row(
                        children: [
                          Icon(Icons.point_of_sale_rounded, color: colorScheme.primary),
                          const Gap(10),
                          const Expanded(
                            child: Text(
                              'Treasurer: Record Cash / M-Pesa SMS',
                              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                          Icon(
                            _showTreasurerForm
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                          ),
                        ],
                      ),
                    ),
                    if (_showTreasurerForm) ...[
                      const Gap(10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                          onPressed: () =>
                              unawaited(_openPasteMpesaSmsSheet(fillTreasurerForm: true)),
                          icon: const Icon(Icons.sms_outlined, size: 16),
                          label: const Text('Paste Received M-Pesa SMS'),
                        ),
                      ),
                      const Gap(4),
                      if (members.isNotEmpty)
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: effectiveMemberId,
                          decoration: const InputDecoration(labelText: 'Member'),
                          items: [
                            for (final m in members)
                              DropdownMenuItem(
                                value: m.id,
                                child: Text('${m.fullName} (${m.role})'),
                              ),
                          ],
                          onChanged: (val) => setState(() => _selectedMemberId = val),
                        ),
                      if (rules.isNotEmpty) ...[
                        const Gap(10),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: effectiveCashRule?.id,
                          decoration: const InputDecoration(labelText: 'Contribution Pot'),
                          items: [
                            for (final r in rules)
                              DropdownMenuItem(
                                value: r.id,
                                child: Text('${r.name} (${formatKes(r.amount)})'),
                              ),
                          ],
                          onChanged: (val) {
                            final chosen = rules.where((r) => r.id == val).firstOrNull;
                            setState(() {
                              _selectedCashRuleId = val;
                              if (chosen != null) {
                                _cashAmtCtrl.text = (double.tryParse(chosen.amount) ?? 1000)
                                    .toStringAsFixed(0);
                              }
                            });
                          },
                        ),
                      ],
                      const Gap(10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _cashAmtCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Amount (KES)'),
                            ),
                          ),
                          const Gap(10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: _selectedMethod,
                              decoration: const InputDecoration(labelText: 'Method'),
                              items: const [
                                DropdownMenuItem(value: 'CASH', child: Text('CASH')),
                                DropdownMenuItem(value: 'MPESA', child: Text('MPESA')),
                                DropdownMenuItem(value: 'BANK_TRANSFER', child: Text('BANK')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedMethod = val);
                              },
                            ),
                          ),
                        ],
                      ),
                      const Gap(10),
                      TextField(
                        controller: _cashRefCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Receipt / Reference (optional)',
                        ),
                      ),
                      const Gap(14),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => unawaited(
                                  _logOfflineContribution(
                                    groupId: active.groupId,
                                    memberId: effectiveMemberId,
                                    memberName: effectiveMemberName,
                                    cashRule: effectiveCashRule,
                                  ),
                                ),
                          icon: const Icon(Icons.save_alt_rounded, size: 18),
                          label: const Text('Record Receipt'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StitchPotMultiSelectCard extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.isRadioStyle = false,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool isRadioStyle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedIcon = isRadioStyle
        ? Icons.radio_button_checked_rounded
        : Icons.check_circle_rounded;
    final unselectedIcon = isRadioStyle ? Icons.radio_button_off_rounded : Icons.circle_outlined;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? colorScheme.surfaceContainerLow : colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? selectedIcon : unselectedIcon,
                color: selected ? colorScheme.primary : colorScheme.outline,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

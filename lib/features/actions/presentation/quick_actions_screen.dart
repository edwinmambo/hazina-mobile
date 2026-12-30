import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Polished Contribute & Actions screen:
/// - Multi-select published contribution pots (select 1, 2, or all active pots -> auto-sums KES!)
/// - Chair-published optional pots require explicit "Accept & Join Pot" before contributing
/// - Giant 56px primary M-Pesa payment button + Island-style notifications
class QuickActionsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuickActionsScreen> createState() => _QuickActionsScreenState();
}

class _QuickActionsScreenState extends ConsumerState<QuickActionsScreen> {
  final _mpesaAmtCtrl = TextEditingController(text: '1000');
  final _loanAmtCtrl = TextEditingController(text: '15000');
  final _loanTermCtrl = TextEditingController(text: '3');
  final _loanPurposeCtrl = TextEditingController();

  final _cashAmtCtrl = TextEditingController(text: '1000');
  final _cashRefCtrl = TextEditingController();

  final Set<String> _selectedRuleIds = <String>{};
  bool _initializedDefaultSelection = false;
  bool _isCustomMode = false;

  String? _selectedCashRuleId;
  String? _selectedMemberId;
  String _selectedMethod = 'CASH';
  bool _showLoanForm = false;
  bool _showTreasurerForm = false;
  bool _busy = false;

  @override
  void dispose() {
    _mpesaAmtCtrl.dispose();
    _loanAmtCtrl.dispose();
    _loanTermCtrl.dispose();
    _loanPurposeCtrl.dispose();
    _cashAmtCtrl.dispose();
    _cashRefCtrl.dispose();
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

  Future<void> _payViaMpesa({
    required String groupId,
    required String membershipId,
    required String memberName,
    required List<RulePotItem> selectedRules,
  }) async {
    final cleanedTotal = sanitizeMoneyInput(_mpesaAmtCtrl.text);
    if (cleanedTotal == '0.00') {
      _notify('Enter a valid KES amount to contribute', isError: true);
      return;
    }

    setState(() => _busy = true);
    try {
      // Multi-pot checkout: if 2+ pots are selected and user kept the summed total (or custom split),
      // post each selected pot accurately to its dedicated pot ledger!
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

    // Remove stale IDs if group changed and initialize first pot once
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

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 36),
      children: [
        // Step 1: Multi-Select Published Contribution Pots
        HazinaFadeSlide(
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
            index: 1,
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

        // Step 2: Confirm KES Amount + Giant M-Pesa Action Button
        HazinaFadeSlide(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '2. Confirm KES amount',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (!isCustomSelected && selectedRules.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${selectedRules.length} pots combined',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
              const Gap(12),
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
                                readOnly: !isCustomSelected && selectedRules.length > 1,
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
                      const Gap(14),
                      Divider(height: 1, color: colorScheme.outlineVariant),
                      const Gap(12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'M-Pesa STK Push to',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            auth.user?.phone ?? '+254 7XX XXX XXX',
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
                  icon: const Icon(Icons.send_to_mobile_rounded, size: 21),
                  label: Text(
                    _busy
                        ? 'Sending M-Pesa Prompt...'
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
                              'Treasurer: Record Cash / Manual Receipt',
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
                      const Gap(14),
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

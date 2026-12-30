import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:flutter_starter/shared/widgets/hazina_privacy_text.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Pot Transparency & Rotational Turns screen with:
/// - Treasurer-only WhatsApp summary sharing
/// - High-contrast Light & Dark mode status badges + MySafaricom Gaussian blur
/// - Multiple Hands ("2x+ Slots") & Mid-Cycle Joiners with Catch-Up
/// - Per-Pot Grace Period & Late Fines + Treasurer Hidden Payout Transaction Cost
class PotTransparencyTurnsScreen extends ConsumerStatefulWidget {
  const new({required this.active, required this.ruleId, super.key});

  final MobileMembership active;
  final String ruleId;

  @override
  ConsumerState<PotTransparencyTurnsScreen> createState() => _PotTransparencyTurnsScreenState();
}

class _PotTransparencyTurnsScreenState extends ConsumerState<PotTransparencyTurnsScreen> {
  String? _swapFirstSlotId;
  bool _busy = false;

  void _notify(String title, {String? subtitle, bool isError = false}) {
    if (!mounted) return;
    HazinaIslandNotification.show(context, title: title, subtitle: subtitle, isError: isError);
  }

  String _buildLiveWhatsappSummary({
    required RulePotItem rule,
    required List<Map<String, dynamic>> peers,
    required List<Map<String, dynamic>> slots,
  }) {
    if (rule.whatsappSummary.trim().isNotEmpty) {
      return rule.whatsappSummary.trim();
    }
    final currency = widget.active.currency;
    final expected = double.tryParse(rule.expectedPerRound) ?? 0;
    final collected = double.tryParse(rule.currentPeriodCollected) ?? 0;
    final pct = expected > 0 ? ((collected / expected) * 100).round() : 0;

    final participating = peers.where((p) => p['status'] != 'NOT_OPTED_IN').toList();
    final paidNames = <String>[];
    final pendingNames = <String>[];
    var totalHands = 0;
    var paidHands = 0;

    for (final p in participating) {
      final rawName = (p['fullName']?.toString() ?? 'Member').split(' ').first;
      final hands = (p['handsCount'] as num?)?.toInt() ?? 1;
      final label = hands > 1 ? '$rawName (${hands}x)' : rawName;
      totalHands += hands;
      if (p['status'] == 'PAID') {
        paidHands += hands;
        paidNames.add(label);
      } else {
        pendingNames.add(label);
      }
    }
    if (totalHands == 0) totalHands = rule.effectiveHands;

    final activeTurn =
        slots.where((s) => s['status'] == 'COLLECTING').firstOrNull ??
        slots.where((s) => s['status'] == 'UPCOMING').firstOrNull;

    final potLine =
        'Pot: ${formatKes(rule.currentPeriodCollected, currency: currency)} / '
        '${formatKes(rule.expectedPerRound, currency: currency)} '
        '($pct% · $paidHands/$totalHands hands)';
    final dueLine = rule.dueDayOfMonth != null
        ? 'Due: Day ${rule.dueDayOfMonth}'
              '${rule.gracePeriodDays > 0 ? ' (+${rule.gracePeriodDays}d grace)' : ''}'
              '${(double.tryParse(rule.lateFineAmount) ?? 0) > 0 ? ' · Fine ${formatKes(rule.lateFineAmount, currency: currency)}' : ''}'
        : null;

    final lines = <String>[
      '*${widget.active.groupName} · ${rule.name}*',
      potLine,
      if (activeTurn != null)
        'Next Turn: ${activeTurn['recipientName']} (${activeTurn['periodLabel']})',
      ?dueLine,
      'Paid (${paidNames.length}): ${paidNames.isEmpty ? 'None yet' : paidNames.join(', ')}',
      'Pending (${pendingNames.length}): ${pendingNames.isEmpty ? 'All settled!' : pendingNames.join(', ')}',
    ];
    return lines.join('\n');
  }

  Future<void> _copyWhatsappSummary({
    required RulePotItem rule,
    required List<Map<String, dynamic>> peers,
    required List<Map<String, dynamic>> slots,
  }) async {
    final text = _buildLiveWhatsappSummary(rule: rule, peers: peers, slots: slots);
    final opened = await HazinaExternalLauncher.openWhatsApp(message: text);
    _notify(
      opened ? 'Opening WhatsApp...' : 'WhatsApp contribution summary copied!',
      subtitle: 'Ready for Treasurer to share in WhatsApp',
    );
  }

  Future<void> _openOptInSheet(RulePotItem rule) async {
    final colorScheme = Theme.of(context).colorScheme;
    final baseAmt = double.tryParse(rule.amount) ?? 0;
    var selectedHands = 1;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad = MediaQuery.paddingOf(sheetCtx).bottom + 26;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rule.isParticipating ? 'Update Optional Pot' : 'Accept & Join ${rule.name}',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'Published by your Chairman as an optional pot. Choose how many hands you want:',
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final h in [1, 2, 3])
                        ChoiceChip(
                          label: Text(
                            '$h ${h == 1 ? 'Hand' : 'Hands'} · '
                            '${formatKes((baseAmt * h).toStringAsFixed(2), currency: widget.active.currency)}',
                          ),
                          selected: selectedHands == h,
                          onSelected: (_) => setModalState(() => selectedHands = h),
                        ),
                    ],
                  ),
                  const Gap(20),
                  Row(
                    children: [
                      if (rule.isParticipating && !rule.isMandatory && !rule.isOptInLocked) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              Navigator.of(sheetCtx).pop();
                              setState(() => _busy = true);
                              try {
                                await ref
                                    .read(chamaSetupRepositoryProvider)
                                    .toggleRuleOptIn(
                                      groupId: widget.active.groupId,
                                      ruleId: rule.id,
                                      optIn: false,
                                    );
                                _notify('Opted out of ${rule.name}');
                              } on Object catch (e) {
                                _notify(
                                  ChamaSetupRepository.extractError(e, 'Could not opt out'),
                                  isError: true,
                                );
                              } finally {
                                if (mounted) setState(() => _busy = false);
                              }
                            },
                            child: const Text('Opt Out'),
                          ),
                        ),
                        const Gap(10),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            Navigator.of(sheetCtx).pop();
                            setState(() => _busy = true);
                            try {
                              await ref
                                  .read(chamaSetupRepositoryProvider)
                                  .toggleRuleOptIn(
                                    groupId: widget.active.groupId,
                                    ruleId: rule.id,
                                    optIn: true,
                                    handsCount: selectedHands,
                                  );
                              _notify(
                                'Accepted ${rule.name}!',
                                subtitle:
                                    '$selectedHands ${selectedHands == 1 ? 'hand' : 'hands'} active',
                              );
                            } on Object catch (e) {
                              _notify(
                                ChamaSetupRepository.extractError(e, 'Could not accept pot'),
                                isError: true,
                              );
                            } finally {
                              if (mounted) setState(() => _busy = false);
                            }
                          },
                          child: const Text('Accept & Confirm'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openChairHandsAndMidCycleSheet({
    required RulePotItem rule,
    required List<Map<String, dynamic>> peers,
  }) async {
    if (peers.isEmpty) return;
    final colorScheme = Theme.of(context).colorScheme;
    var selectedMemberId = peers.first['membershipId']?.toString() ?? '';
    var selectedHands = (peers.first['handsCount'] as num?)?.toInt().clamp(1, 5) ?? 1;
    var isMidCycleJoin = peers.first['status'] == 'NOT_OPTED_IN';
    final catchUpCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad =
            MediaQuery.viewInsetsOf(sheetCtx).bottom + MediaQuery.paddingOf(sheetCtx).bottom + 26;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Hands & Mid-Cycle Joiners',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'Assign multiple hands (2x/3x slots) or admit a mid-cycle member with catch-up.',
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(14),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedMemberId,
                    decoration: const InputDecoration(labelText: 'Select Member'),
                    items: [
                      for (final p in peers)
                        DropdownMenuItem(
                          value: p['membershipId']?.toString() ?? '',
                          child: Text(
                            '${p['fullName']} '
                            '(${p['status'] == 'NOT_OPTED_IN' ? 'Not in pot' : '${(p['handsCount'] as num?)?.toInt() ?? 1}x hand'})',
                          ),
                        ),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      final row = peers.where((p) => p['membershipId'] == val).firstOrNull;
                      setModalState(() {
                        selectedMemberId = val;
                        selectedHands = ((row?['handsCount'] as num?)?.toInt() ?? 1).clamp(1, 5);
                        isMidCycleJoin = row?['status'] == 'NOT_OPTED_IN';
                      });
                    },
                  ),
                  const Gap(12),
                  Text(
                    'Number of hands / turns in this pot',
                    style: Theme.of(ctx).textTheme.labelMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final h in [1, 2, 3, 4, 5])
                        ChoiceChip(
                          label: Text('${h}x'),
                          selected: selectedHands == h,
                          onSelected: (_) => setModalState(() => selectedHands = h),
                        ),
                    ],
                  ),
                  const Gap(8),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Mid-cycle joiner (admit even if opt-in locked)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Auto-computes catch-up from paid rounds unless overridden below',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: isMidCycleJoin,
                    onChanged: (v) => setModalState(() => isMidCycleJoin = v),
                  ),
                  if (isMidCycleJoin) ...[
                    const Gap(6),
                    TextField(
                      controller: catchUpCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Custom Catch-Up Balance (KES, optional)',
                        hintText: 'Leave blank to auto-calculate from paid rounds',
                      ),
                    ),
                  ],
                  const Gap(18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        setState(() => _busy = true);
                        try {
                          final repo = ref.read(chamaSetupRepositoryProvider);
                          if (isMidCycleJoin) {
                            await repo.midCycleJoin(
                              groupId: widget.active.groupId,
                              ruleId: rule.id,
                              membershipId: selectedMemberId,
                              handsCount: selectedHands,
                              catchUpAmount: catchUpCtrl.text,
                            );
                            _notify(
                              'Admitted mid-cycle!',
                              subtitle: '$selectedHands hand(s) enrolled',
                            );
                          } else {
                            await repo.setMemberHands(
                              groupId: widget.active.groupId,
                              ruleId: rule.id,
                              membershipId: selectedMemberId,
                              handsCount: selectedHands,
                            );
                            _notify('Updated member to $selectedHands hand(s)!');
                          }
                        } on Object catch (e) {
                          _notify(
                            ChamaSetupRepository.extractError(e, 'Could not update member hands'),
                            isError: true,
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                      child: Text(isMidCycleJoin ? 'Admit Mid-Cycle' : 'Save Member Hands'),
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

  Future<void> _openPayoutSheet(RulePotItem rule, Map<String, dynamic> slot) async {
    final slotId = slot['id']?.toString() ?? '';
    if (slotId.isEmpty) return;
    final recipient = slot['recipientName']?.toString() ?? 'Recipient';
    final expected = slot['expectedAmount']?.toString() ?? '0.00';
    final amtCtrl = TextEditingController(
      text: (double.tryParse(expected) ?? 0).toStringAsFixed(0),
    );
    final feeCtrl = TextEditingController();
    var showFeeField = false;
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad =
            MediaQuery.viewInsetsOf(sheetCtx).bottom + MediaQuery.paddingOf(sheetCtx).bottom + 26;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Disburse Payout to $recipient',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'Posts directly to your double-entry ledger.',
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(16),
                  TextField(
                    controller: amtCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Payout Amount (${widget.active.currency})',
                    ),
                  ),
                  const Gap(10),
                  // Hidden / Collapsible Transfer Cost Input for Treasurer
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setModalState(() => showFeeField = !showFeeField),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 16,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const Gap(6),
                          Expanded(
                            child: Text(
                              showFeeField
                                  ? 'Hide transfer / M-Pesa transaction cost'
                                  : '+ Log hidden transfer / M-Pesa transaction cost (optional)',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (showFeeField) ...[
                    const Gap(6),
                    TextField(
                      controller: feeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Transaction Cost / M-Pesa Tariff (${widget.active.currency})',
                        hintText: 'e.g. 35 or 108',
                        helperText: 'Tracked quietly under Chama Operating Expenses (5000)',
                      ),
                    ),
                  ],
                  const Gap(20),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(chamaSetupRepositoryProvider)
                              .disburseSlotPayout(
                                groupId: widget.active.groupId,
                                ruleId: rule.id,
                                slotId: slotId,
                                amount: amtCtrl.text,
                                transactionFee: feeCtrl.text,
                              );
                          _notify(
                            'Payout disbursed to $recipient!',
                            subtitle: feeCtrl.text.trim().isNotEmpty
                                ? 'Transfer fee logged to Chama expenses'
                                : 'Ledger balanced',
                          );
                        } on Object catch (e) {
                          _notify(
                            ChamaSetupRepository.extractError(e, 'Could not disburse payout'),
                            isError: true,
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                      icon: const Icon(Icons.payments_rounded),
                      label: const Text('Confirm & Pay Out'),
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

  Future<void> _handleApplyLateFines(RulePotItem rule) async {
    setState(() => _busy = true);
    try {
      final res = await ref
          .read(chamaSetupRepositoryProvider)
          .applyLateFines(groupId: widget.active.groupId, ruleId: rule.id);
      final assessed = (res['assessedCount'] as num?)?.toInt() ?? 0;
      final skipped = (res['skippedAlreadyFinedCount'] as num?)?.toInt() ?? 0;
      if (assessed > 0) {
        _notify('Late fines posted!', subtitle: '$assessed unpaid member(s) assessed');
      } else if (skipped > 0) {
        _notify('Already fined for this period', subtitle: '$skipped overdue member(s) skipped');
      } else {
        _notify('All participating members are settled!');
      }
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not apply late fines'), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final blurred = ref.watch(privacyBlurControllerProvider);
    final rules =
        ref.watch(groupRulesStreamProvider(widget.active.groupId)).value ?? const <RulePotItem>[];
    final rule = rules.where((r) => r.id == widget.ruleId).firstOrNull;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final brightness = theme.brightness;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    if (rule == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Contribution Pot')),
        body: const Center(child: Text('Contribution rule not found.')),
      );
    }

    final expected = double.tryParse(rule.expectedPerRound) ?? 0;
    final collected = double.tryParse(rule.currentPeriodCollected) ?? 0;
    final progress = expected > 0 ? (collected / expected).clamp(0.0, 1.0) : 0.0;
    final fineVal = double.tryParse(rule.lateFineAmount) ?? 0;

    final peers =
        (jsonDecode(rule.memberContributionsJson) as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .toList()
          ..sort((a, b) {
            final aMe = a['isMe'] == true ? 0 : 1;
            final bMe = b['isMe'] == true ? 0 : 1;
            return aMe.compareTo(bMe);
          });

    final slots = (jsonDecode(rule.slotsJson) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();

    final handsSubtitle = rule.effectiveHands != rule.participantCount
        ? '${rule.participantCount} members · ${rule.effectiveHands} hands'
        : '${rule.participantCount} members';

    final (paidBg, paidFg, _) = AppTheme.statusColors('PAID', brightness);
    final (warnBg, warnFg, _) = AppTheme.statusColors('PARTIAL', brightness);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
        title: Row(
          children: [
            Material(
              color: colorScheme.surfaceContainerLow,
              shape: CircleBorder(side: BorderSide(color: colorScheme.outlineVariant)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(),
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(Icons.arrow_back_rounded, size: 19, color: colorScheme.onSurface),
                ),
              ),
            ),
            const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rule.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  HazinaPrivacyBlur(
                    blurred: blurred,
                    child: Text(
                      '${formatKes(rule.amount, currency: widget.active.currency)} / '
                      '${rule.displayFrequency} · $handsSubtitle',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!rule.isMandatory && !rule.isOptInLocked)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: ActionChip(
                backgroundColor: rule.isParticipating ? paidBg : colorScheme.surfaceContainerLow,
                label: Text(
                  rule.isParticipating ? 'Accepted' : 'Accept Pot',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: rule.isParticipating ? paidFg : colorScheme.primary,
                  ),
                ),
                onPressed: _busy ? null : () => unawaited(_openOptInSheet(rule)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(color: paidBg, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  rule.isMandatory ? 'Mandatory' : 'Locked In',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: paidFg),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 36),
        children: [
          // 1. Pot Progress Summary + Grace/Fine Rule + Treasurer-Only WhatsApp Share
          HazinaFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Pot Collected',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(8),
                      Flexible(
                        child: HazinaPrivacyBlur(
                          blurred: blurred,
                          child: Text(
                            '${formatKes(rule.currentPeriodCollected, currency: widget.active.currency)} / '
                            '${formatKes(rule.expectedPerRound, currency: widget.active.currency)}',
                            textAlign: TextAlign.end,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(10),
                  AnimatedProgressBar(progress: progress),
                  if (rule.hasFineOrDueRule) ...[
                    const Gap(12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: warnBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 16, color: warnFg),
                          const Gap(8),
                          Expanded(
                            child: HazinaPrivacyBlur(
                              blurred: blurred,
                              child: Text(
                                [
                                  if (rule.dueDayOfMonth != null) 'Due day ${rule.dueDayOfMonth}',
                                  if (rule.gracePeriodDays > 0) '${rule.gracePeriodDays}d grace',
                                  if (fineVal > 0)
                                    '${formatKes(rule.lateFineAmount, currency: widget.active.currency)} late fine',
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: warnFg,
                                ),
                              ),
                            ),
                          ),
                          if (fineVal > 0 &&
                              (widget.active.isChair || widget.active.isTreasurer)) ...[
                            const Gap(8),
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: warnFg,
                              ),
                              onPressed: _busy
                                  ? null
                                  : () => unawaited(_handleApplyLateFines(rule)),
                              child: const Text(
                                'Apply Fines',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const Gap(12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Every member's contribution is visible to all participating members.",
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                      // Strictly Treasurer-Only WhatsApp Share
                      if (widget.active.isTreasurer) ...[
                        const Gap(10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: colorScheme.surfaceContainerLowest,
                          ),
                          onPressed: () => unawaited(
                            _copyWhatsappSummary(rule: rule, peers: peers, slots: slots),
                          ),
                          icon: const Icon(Icons.share_rounded, size: 15),
                          label: const Text('Copy WhatsApp'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Gap(24),

          // 2. Member Contributions Divided Card
          HazinaFadeSlide(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Member Contributions',
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (widget.active.isChair)
                      TextButton.icon(
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        onPressed: _busy
                            ? null
                            : () => unawaited(
                                _openChairHandsAndMidCycleSheet(rule: rule, peers: peers),
                              ),
                        icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                        label: const Text('Hands / Mid-Cycle'),
                      )
                    else
                      Text(
                        rule.displayFrequency,
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const Gap(12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < peers.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                        _PeerStandingRow(
                          peer: peers[i],
                          ruleAmount: rule.amount,
                          currency: widget.active.currency,
                          blurred: blurred,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. Rotational Turns & Special Occasions
          if (rule.isMerryGoRound && slots.isNotEmpty) ...[
            const Gap(24),
            HazinaFadeSlide(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${slots.length}-Round Rotational Turns',
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      HazinaMoneyText(
                        amount: rule.expectedPerRound,
                        currency: widget.active.currency,
                        blurred: blurred,
                        suffix: ' / turn',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                  if (widget.active.isChair) ...[
                    const Gap(10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () async {
                                    setState(() => _busy = true);
                                    try {
                                      await ref
                                          .read(chamaSetupRepositoryProvider)
                                          .ballotShuffle(
                                            groupId: widget.active.groupId,
                                            ruleId: rule.id,
                                          );
                                      _notify('Unpaid turns ballot-shuffled!');
                                    } on Object catch (e) {
                                      _notify(
                                        ChamaSetupRepository.extractError(
                                          e,
                                          'Ballot shuffle failed',
                                        ),
                                        isError: true,
                                      );
                                    } finally {
                                      if (mounted) setState(() => _busy = false);
                                    }
                                  },
                            icon: const Icon(Icons.shuffle_rounded, size: 17),
                            label: const Text('Ballot Shuffle'),
                          ),
                        ),
                        const Gap(8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              if (_swapFirstSlotId != null) {
                                setState(() => _swapFirstSlotId = null);
                              } else {
                                _notify(
                                  'Swap mode',
                                  subtitle: 'Tap "Swap" beside any two unpaid turns below',
                                );
                              }
                            },
                            icon: const Icon(Icons.swap_vert_rounded, size: 17),
                            label: Text(_swapFirstSlotId != null ? 'Cancel Swap' : 'Swap Turns'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Gap(12),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < slots.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                          _RotationalSlotRow(
                            slot: slots[i],
                            currency: widget.active.currency,
                            blurred: blurred,
                            isChair: widget.active.isChair,
                            isTreasurer: widget.active.isTreasurer,
                            isSelectedForSwap: _swapFirstSlotId == slots[i]['id']?.toString(),
                            busy: _busy,
                            onTapSwap: () => unawaited(
                              _handleSlotSwapTap(rule.id, slots[i]['id']?.toString() ?? ''),
                            ),
                            onTapPayout: () => unawaited(_openPayoutSheet(rule, slots[i])),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleSlotSwapTap(String ruleId, String slotId) async {
    if (slotId.isEmpty) return;
    if (_swapFirstSlotId == null) {
      setState(() => _swapFirstSlotId = slotId);
      _notify('First turn selected', subtitle: 'Now tap Swap on the second unpaid turn');
      return;
    }
    if (_swapFirstSlotId == slotId) {
      setState(() => _swapFirstSlotId = null);
      return;
    }
    final first = _swapFirstSlotId!;
    setState(() {
      _swapFirstSlotId = null;
      _busy = true;
    });
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .swapSlots(
            groupId: widget.active.groupId,
            ruleId: ruleId,
            slotAId: first,
            slotBId: slotId,
          );
      _notify('Rotational turns swapped!');
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not swap turns'), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _PeerStandingRow extends StatelessWidget {
  const new({
    required this.peer,
    required this.ruleAmount,
    required this.currency,
    required this.blurred,
  });

  final Map<String, dynamic> peer;
  final String ruleAmount;
  final String currency;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMe = peer['isMe'] == true;
    final fullName = peer['fullName']?.toString() ?? 'Member';
    final role = peer['role']?.toString() ?? 'MEMBER';
    final isAsst = peer['isAssistant'] == true;
    final roleLabel = isAsst ? 'Asst $role' : role;
    final status = peer['status']?.toString() ?? 'PENDING';
    final periodPaid = peer['periodPaid']?.toString() ?? '0.00';
    final handsCount = (peer['handsCount'] as num?)?.toInt() ?? 1;
    final joinedMidCycle = peer['joinedMidCycle'] == true;
    final catchUpStr = peer['catchUpAmount']?.toString() ?? '0.00';
    final catchUpVal = double.tryParse(catchUpStr) ?? 0;

    final targetVal =
        double.tryParse(peer['periodExpected']?.toString() ?? '') ??
        ((double.tryParse(ruleAmount) ?? 0) * handsCount);
    final paidVal = double.tryParse(periodPaid) ?? 0;
    final remaining = (targetVal - paidVal).clamp(0, double.infinity);

    final pillText = switch (status) {
      'PAID' => 'Paid',
      'PARTIAL' => 'Partial',
      'NOT_OPTED_IN' => 'Not Opted In',
      _ => 'Pending',
    };
    final (pillBg, pillFg, _) = AppTheme.statusColors(status, theme.brightness);

    final extraBadges = <String>[
      if (status != 'NOT_OPTED_IN' && handsCount > 1) '${handsCount}x Hands',
      if (joinedMidCycle && catchUpVal > 0)
        'Mid-cycle +${formatKes(catchUpStr, currency: currency)} catch-up'
      else if (joinedMidCycle)
        'Mid-cycle',
    ];

    final baseSubtitle = switch (status) {
      'PAID' => '$roleLabel · Contributed',
      'PARTIAL' => '${formatKes(remaining.toStringAsFixed(2), currency: currency)} remaining',
      'NOT_OPTED_IN' => 'Not enrolled in this pot',
      _ => '$roleLabel · Awaiting contribution',
    };
    final subtitle = extraBadges.isEmpty
        ? baseSubtitle
        : '$baseSubtitle · ${extraBadges.join(' · ')}';

    return Container(
      color: isMe ? colorScheme.surfaceContainerLow.withValues(alpha: 0.7) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? 'You ($fullName)' : '$fullName · $roleLabel',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: status == 'NOT_OPTED_IN'
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                HazinaPrivacyBlur(
                  blurred: blurred && (status == 'PARTIAL' || catchUpVal > 0),
                  child: Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          if (status != 'NOT_OPTED_IN') ...[
            HazinaMoneyText(
              amount: periodPaid,
              currency: currency,
              blurred: blurred,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(999)),
            child: Text(
              pillText,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: pillFg),
            ),
          ),
        ],
      ),
    );
  }
}

class _RotationalSlotRow extends StatelessWidget {
  const new({
    required this.slot,
    required this.currency,
    required this.blurred,
    required this.isChair,
    required this.isTreasurer,
    required this.isSelectedForSwap,
    required this.busy,
    required this.onTapSwap,
    required this.onTapPayout,
  });

  final Map<String, dynamic> slot;
  final String currency;
  final bool blurred;
  final bool isChair;
  final bool isTreasurer;
  final bool isSelectedForSwap;
  final bool busy;
  final VoidCallback onTapSwap;
  final VoidCallback onTapPayout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isOccasion = slot['recipientType'] == 'OCCASION';
    final status = slot['status']?.toString() ?? 'UPCOMING';
    final isPaidOut = status == 'PAID_OUT';
    final isActive = status == 'COLLECTING';
    final periodLabel = slot['periodLabel']?.toString() ?? 'Turn';
    final recipient = slot['recipientName']?.toString() ?? 'Recipient';
    final expected = slot['expectedAmount']?.toString() ?? '0.00';
    final (_, paidFg, _) = AppTheme.statusColors('PAID', theme.brightness);

    final rowBg = isOccasion
        ? colorScheme.tertiaryContainer.withValues(alpha: 0.22)
        : (isActive ? colorScheme.surfaceContainerLow : null);

    return Container(
      color: rowBg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$periodLabel · $recipient',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isOccasion
                        ? colorScheme.tertiary
                        : (isActive ? colorScheme.primary : colorScheme.onSurface),
                  ),
                ),
                const SizedBox(height: 2),
                HazinaPrivacyBlur(
                  blurred: blurred,
                  child: Text(
                    '${isOccasion ? 'Special Occasion' : (isActive ? 'Current Turn' : 'Payout')} · '
                    '${formatKes(expected, currency: currency)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isPaidOut)
            Text(
              'Paid Out',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: paidFg),
            )
          else ...[
            if (isChair)
              TextButton(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                onPressed: busy ? null : onTapSwap,
                child: Text(isSelectedForSwap ? 'Selected' : 'Swap'),
              ),
            if (isTreasurer)
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: busy ? null : onTapPayout,
                child: const Text('Pay Out'),
              )
            else if (isOccasion)
              Icon(Icons.celebration_rounded, size: 20, color: colorScheme.tertiary)
            else if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Active',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimary,
                  ),
                ),
              )
            else
              Text(
                'Upcoming',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

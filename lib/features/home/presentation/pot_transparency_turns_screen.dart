import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Pot Transparency & Rotational Turns screen translated directly
/// from Stitch `PotTransparencyTurns.html`, enhanced with:
/// 1. 1-Tap WhatsApp / SMS Summary copy
/// 2. Multiple Hands ("2+ Slots/Hands") & Mid-Cycle Joiners with Catch-Up
/// 3. Per-Pot Grace Period & Automatic Double-Entry Late Fines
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

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
    await Clipboard.setData(ClipboardData(text: text));
    _notify('WhatsApp pot summary copied to clipboard!');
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
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Join ${rule.name}',
                    style: Theme.of(ctx).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'Choose how many hands (slots) you want to hold in this cycle:',
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(14),
                  Wrap(
                    spacing: 8,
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
                  const Gap(18),
                  Row(
                    children: [
                      if (rule.isParticipating) ...[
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
                                _notify(ChamaSetupRepository.extractError(e, 'Could not opt out'));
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
                                'Enrolled with $selectedHands ${selectedHands == 1 ? 'hand' : 'hands'}!',
                              );
                            } on Object catch (e) {
                              _notify(
                                ChamaSetupRepository.extractError(e, 'Could not update opt-in'),
                              );
                            } finally {
                              if (mounted) setState(() => _busy = false);
                            }
                          },
                          child: const Text('Confirm Hands'),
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
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Hands & Mid-Cycle Joiners',
                    style: Theme.of(ctx).textTheme.titleMedium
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
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
                  const Gap(16),
                  SizedBox(
                    width: double.infinity,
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
                            _notify('Member admitted mid-cycle ($selectedHands hand(s))!');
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

  Future<void> _handleApplyLateFines(RulePotItem rule) async {
    setState(() => _busy = true);
    try {
      final res = await ref
          .read(chamaSetupRepositoryProvider)
          .applyLateFines(groupId: widget.active.groupId, ruleId: rule.id);
      final assessed = (res['assessedCount'] as num?)?.toInt() ?? 0;
      final skipped = (res['skippedAlreadyFinedCount'] as num?)?.toInt() ?? 0;
      if (assessed > 0) {
        _notify('Posted late fines for $assessed unpaid member(s) to ledger!');
      } else if (skipped > 0) {
        _notify('All $skipped overdue member(s) were already fined for this period.');
      } else {
        _notify('No unpaid members to fine for this period!');
      }
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not apply late fines'));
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${formatKes(rule.amount, currency: widget.active.currency, blurred: blurred)} / '
                    '${rule.displayFrequency} · $handsSubtitle',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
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
                backgroundColor: rule.isParticipating
                    ? AppTheme.successContainer
                    : colorScheme.surfaceContainerLow,
                label: Text(
                  rule.isParticipating ? 'Opted In' : 'Opt In',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: rule.isParticipating ? AppTheme.onSuccessContainer : colorScheme.primary,
                  ),
                ),
                onPressed: _busy ? null : () => unawaited(_openOptInSheet(rule)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.successContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  rule.isMandatory ? 'Mandatory' : 'Opted In',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSuccessContainer,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // 1. Pot Progress Summary + WhatsApp Summary + Grace/Fine Rule
          HazinaFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(8),
                      Flexible(
                        child: Text(
                          '${formatKes(rule.currentPeriodCollected, currency: widget.active.currency, blurred: blurred)} / '
                          '${formatKes(rule.expectedPerRound, currency: widget.active.currency, blurred: blurred)}',
                          textAlign: TextAlign.end,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFigures,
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
                        color: AppTheme.warningContainer.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: AppTheme.onWarningContainer,
                          ),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              [
                                if (rule.dueDayOfMonth != null) 'Due day ${rule.dueDayOfMonth}',
                                if (rule.gracePeriodDays > 0) '${rule.gracePeriodDays}d grace',
                                if (fineVal > 0)
                                  '${formatKes(rule.lateFineAmount, currency: widget.active.currency, blurred: blurred)} late fine',
                              ].join(' · '),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.onWarningContainer,
                              ),
                            ),
                          ),
                          if (fineVal > 0 &&
                              (widget.active.isChair || widget.active.isTreasurer)) ...[
                            const Gap(8),
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: AppTheme.onWarningContainer,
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
                      const Gap(8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: colorScheme.surfaceContainerLowest,
                        ),
                        onPressed: () =>
                            unawaited(_copyWhatsappSummary(rule: rule, peers: peers, slots: slots)),
                        icon: const Icon(Icons.share_rounded, size: 15),
                        label: const Text('Copy WhatsApp'),
                      ),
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
                        style: textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant),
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
                      Text(
                        '${formatKes(rule.expectedPerRound, currency: widget.active.currency, blurred: blurred)} / turn',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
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
                            style: OutlinedButton.styleFrom(
                              backgroundColor: colorScheme.surfaceContainerLow,
                              foregroundColor: colorScheme.primary,
                            ),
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
                                      _notify('Unpaid member turns ballot-shuffled!');
                                    } on Object catch (e) {
                                      _notify(
                                        ChamaSetupRepository.extractError(
                                          e,
                                          'Ballot shuffle failed',
                                        ),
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
                            style: OutlinedButton.styleFrom(
                              backgroundColor: _swapFirstSlotId != null
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHigh,
                              foregroundColor: _swapFirstSlotId != null
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurface,
                            ),
                            onPressed: () {
                              if (_swapFirstSlotId != null) {
                                setState(() => _swapFirstSlotId = null);
                              } else {
                                _notify('Tap "Swap" beside any two unpaid turns below.');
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
                            onTapPayout: () => unawaited(
                              _handleSlotPayout(rule.id, slots[i]['id']?.toString() ?? ''),
                            ),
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
      _notify('Now tap Swap on the second unpaid turn.');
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
      _notify(ChamaSetupRepository.extractError(e, 'Could not swap turns'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleSlotPayout(String ruleId, String slotId) async {
    if (slotId.isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .disburseSlotPayout(groupId: widget.active.groupId, ruleId: ruleId, slotId: slotId);
      _notify('Payout posted to double-entry ledger!');
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not disburse payout'));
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
    final colorScheme = Theme.of(context).colorScheme;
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

    final (pillText, pillBg, pillFg) = switch (status) {
      'PAID' => ('Paid', AppTheme.successContainer, AppTheme.onSuccessContainer),
      'PARTIAL' => ('Partial', AppTheme.warningContainer, AppTheme.onWarningContainer),
      'NOT_OPTED_IN' => (
        'Not Opted In',
        colorScheme.surfaceContainerHigh,
        colorScheme.onSurfaceVariant,
      ),
      _ => ('Pending', colorScheme.errorContainer, colorScheme.onErrorContainer),
    };

    final extraBadges = <String>[
      if (status != 'NOT_OPTED_IN' && handsCount > 1) '${handsCount}x Hands',
      if (joinedMidCycle && catchUpVal > 0)
        'Mid-cycle +${formatKes(catchUpStr, currency: currency, blurred: blurred)} catch-up'
      else if (joinedMidCycle)
        'Mid-cycle',
    ];

    final baseSubtitle = switch (status) {
      'PAID' => '$roleLabel · Contributed',
      'PARTIAL' =>
        '${formatKes(remaining.toStringAsFixed(2), currency: currency, blurred: blurred)} remaining',
      'NOT_OPTED_IN' => 'Opted out of this cycle',
      _ => '$roleLabel · Awaiting contribution',
    };
    final subtitle = extraBadges.isEmpty
        ? baseSubtitle
        : '$baseSubtitle · ${extraBadges.join(' · ')}';

    return Container(
      color: isMe ? colorScheme.surfaceContainerLow.withValues(alpha: 0.65) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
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
                    fontWeight: FontWeight.w700,
                    color: status == 'NOT_OPTED_IN'
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (status != 'NOT_OPTED_IN') ...[
            Text(
              formatKes(periodPaid, currency: currency, blurred: blurred),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(999)),
            child: Text(
              pillText,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: pillFg),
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
    final colorScheme = Theme.of(context).colorScheme;
    final isOccasion = slot['recipientType'] == 'OCCASION';
    final status = slot['status']?.toString() ?? 'UPCOMING';
    final isPaidOut = status == 'PAID_OUT';
    final isActive = status == 'COLLECTING';
    final periodLabel = slot['periodLabel']?.toString() ?? 'Turn';
    final recipient = slot['recipientName']?.toString() ?? 'Recipient';
    final expected = slot['expectedAmount']?.toString() ?? '0.00';

    final rowBg = isOccasion
        ? colorScheme.tertiaryContainer.withValues(alpha: 0.14)
        : (isActive ? colorScheme.surfaceContainerLow : null);

    return Container(
      color: rowBg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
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
                    fontWeight: FontWeight.w700,
                    color: isOccasion
                        ? colorScheme.tertiary
                        : (isActive ? colorScheme.primary : colorScheme.onSurface),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isOccasion ? 'Special Occasion' : (isActive ? 'Current Turn' : 'Payout')} · '
                  '${formatKes(expected, currency: currency, blurred: blurred)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          if (isPaidOut)
            const Text(
              'Paid Out',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.success),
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
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Active',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onPrimary,
                  ),
                ),
              )
            else
              Text(
                'Upcoming',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

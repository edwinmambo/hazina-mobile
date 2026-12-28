import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/sparkline_card.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _openSetupScreen(BuildContext context, {String? groupId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openPotTransparencySheet(
    BuildContext context,
    WidgetRef ref,
    MobileMembership active,
    RulePotItem rule,
    bool blurred,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _PotTransparencySheet(active: active, initialRuleId: rule.id, blurred: blurred),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final blurred = ref.watch(privacyBlurControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (active == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.groups_2_rounded, size: 48, color: colorScheme.primary),
                  const Gap(12),
                  Text(
                    'Welcome to Hazina',
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(6),
                  Text(
                    'Start your own Chama or join an existing group using an invite code from the top bar.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(18),
                  FilledButton.icon(
                    onPressed: () => unawaited(_openSetupScreen(context)),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    label: const Text('Set Up a New Chama'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final summary = ref.watch(activeMemberSummaryProvider(active.groupId)).value;
    final rules = ref.watch(groupRulesStreamProvider(active.groupId)).value ?? const [];
    final contributions =
        ref.watch(groupContributionsStreamProvider(active.groupId)).value ?? const [];

    final sparklinePoints = <SparklinePoint>[];
    if (summary != null) {
      final rawList = jsonDecode(summary.sparklineJson) as List<dynamic>;
      for (final item in rawList.whereType<Map<String, dynamic>>()) {
        sparklinePoints.add(
          SparklinePoint(
            periodMonth: item['periodMonth']?.toString() ?? '',
            amount: double.tryParse(item['amount']?.toString() ?? '0') ?? 0,
          ),
        );
      }
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Budge-Inspired Deep Obsidian + Royal Indigo Hero Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.obsidianInk, Color(0xFF231F54), AppTheme.royalIndigo],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        active.displayRole,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: Color(0xFFFBBF24),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${summary?.contributionStreakMonths ?? 0}m streak',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(14),
                const Text(
                  'My Total Chama Contributions',
                  style: TextStyle(color: Color(0xFFC7D2FE), fontSize: 13),
                ),
                const Gap(4),
                Text(
                  formatKes(
                    summary?.totalEquity ?? '0.00',
                    currency: active.currency,
                    blurred: blurred,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const Gap(16),
                Row(
                  children: [
                    Expanded(
                      child: _HeroMetric(
                        label: 'Savings Pool',
                        value: formatKes(
                          summary?.savingsBalance ?? '0.00',
                          currency: active.currency,
                          blurred: blurred,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Next Due Date',
                        value: summary?.nextDueDate.isNotEmpty == true
                            ? summary!.nextDueDate
                            : '5th Monthly',
                      ),
                    ),
                  ],
                ),
                if (active.isChair) ...[
                  const Gap(14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () =>
                          unawaited(_openSetupScreen(context, groupId: active.groupId)),
                      icon: const Icon(Icons.tune_rounded, size: 16),
                      label: const Text('Chama Rules & Settings'),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Transparent Contribution Pots & Peer Standing
          if (rules.isNotEmpty) ...[
            const Gap(20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Chama Contribution Pots',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  'Tap a pot to view members',
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const Gap(10),
            for (final rule in rules)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ContributionPotCard(
                  rule: rule,
                  currency: active.currency,
                  blurred: blurred,
                  onTap: () =>
                      unawaited(_openPotTransparencySheet(context, ref, active, rule, blurred)),
                  onToggleOptIn: (!rule.isMandatory && !rule.isOptInLocked)
                      ? () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await ref
                                .read(chamaSetupRepositoryProvider)
                                .toggleRuleOptIn(
                                  groupId: active.groupId,
                                  ruleId: rule.id,
                                  optIn: !rule.isParticipating,
                                );
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  !rule.isParticipating
                                      ? 'Opted into ${rule.name}'
                                      : 'Opted out of ${rule.name}',
                                ),
                              ),
                            );
                          } on Object catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  ChamaSetupRepository.extractError(e, 'Could not update opt-in'),
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                ),
              ),
          ],

          // Active Loan card is ONLY displayed when the Chama offers loans!
          if (active.enableLoans) ...[
            const Gap(6),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.account_balance_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Loan Principal',
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Gap(2),
                          Text(
                            formatKes(
                              summary?.activeLoanPrincipal ?? '0.00',
                              currency: active.currency,
                              blurred: blurred,
                            ),
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    if ((double.tryParse(summary?.unpaidFines ?? '0') ?? 0) > 0)
                      Chip(
                        label: Text(
                          'Fines: ${formatKes(summary!.unpaidFines, blurred: blurred)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],

          if (sparklinePoints.isNotEmpty) ...[
            const Gap(14),
            SparklineCard(
              points: sparklinePoints,
              monthlyTarget: double.tryParse(summary?.monthlyContributionTarget ?? '1000') ?? 1000,
              currentMonthPaid: summary?.currentMonthPaid ?? false,
              blurred: blurred,
            ),
          ],

          const Gap(18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Chama Ledger Activity',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              TextButton.icon(
                onPressed: () => unawaited(ref.read(syncControllerProvider.notifier).syncNow()),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
              ),
            ],
          ),
          const Gap(6),
          if (contributions.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No contributions cached yet — pull down to sync.'),
              ),
            )
          else
            for (final item in contributions.take(15))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(
                      item.memberName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item.periodMonth} · ${item.category} · ${item.paymentMethod}'
                      '${item.externalRef != null ? ' (${item.externalRef})' : ''}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatKes(item.amount, currency: active.currency, blurred: blurred),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        SyncStatusBadge(status: item.syncStatus),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _ContributionPotCard extends StatelessWidget {
  const new({
    required this.rule,
    required this.currency,
    required this.blurred,
    required this.onTap,
    this.onToggleOptIn,
  });

  final RulePotItem rule;
  final String currency;
  final bool blurred;
  final VoidCallback onTap;
  final VoidCallback? onToggleOptIn;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final expected = double.tryParse(rule.expectedPerRound) ?? 0;
    final collected = double.tryParse(rule.currentPeriodCollected) ?? 0;
    final ratio = expected > 0 ? (collected / expected).clamp(0.0, 1.0) : 0.0;
    final accent = rule.isMerryGoRound ? colorScheme.secondary : colorScheme.primary;

    final (statusLabel, statusBg, statusFg) = switch (rule.myStatus) {
      'PAID' => ('Paid', const Color(0xFFD1FAE5), const Color(0xFF065F46)),
      'PARTIAL' => ('Partial', const Color(0xFFFEF3C7), const Color(0xFF92400E)),
      'NOT_OPTED_IN' => (
        'Not Opted In',
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
      ),
      _ => ('Pending', colorScheme.secondaryContainer, colorScheme.onSecondaryContainer),
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      rule.isMerryGoRound ? Icons.autorenew_rounded : Icons.savings_outlined,
                      color: accent,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rule.name,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Gap(2),
                        Text(
                          '${formatKes(rule.amount, currency: currency, blurred: blurred)} · '
                          '${rule.frequency} · '
                          '${rule.isMandatory ? 'Mandatory' : 'Optional Opt-In'}',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(color: statusFg, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const Gap(14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Contribution (Total)',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          formatKes(rule.myTotalContributed, currency: currency, blurred: blurred),
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pot Collected (${rule.participantCount} members)',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          '${formatKes(rule.currentPeriodCollected, currency: currency, blurred: blurred)} / '
                          '${formatKes(rule.expectedPerRound, currency: currency, blurred: blurred)}',
                          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 7,
                  color: accent,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
              const Gap(10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    rule.isMerryGoRound
                        ? 'View members & Merry-Go-Round turns'
                        : 'View all members’ contributions',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (onToggleOptIn != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: onToggleOptIn,
                      child: Text(rule.isParticipating ? 'Opt Out' : 'Opt In'),
                    )
                  else
                    Icon(Icons.chevron_right_rounded, size: 18, color: colorScheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PotTransparencySheet extends ConsumerStatefulWidget {
  const new({required this.active, required this.initialRuleId, required this.blurred});

  final MobileMembership active;
  final String initialRuleId;
  final bool blurred;

  @override
  ConsumerState<_PotTransparencySheet> createState() => _PotTransparencySheetState();
}

class _PotTransparencySheetState extends ConsumerState<_PotTransparencySheet> {
  String? _swapFirstSlotId;
  bool _busy = false;

  void _notify(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final rules =
        ref.watch(groupRulesStreamProvider(widget.active.groupId)).value ?? const <RulePotItem>[];
    final rule = rules.where((r) => r.id == widget.initialRuleId).firstOrNull;
    if (rule == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Contribution rule not found.'),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) {
        return ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(rule.name, style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const Gap(4),
            Text(
              '${formatKes(rule.amount, currency: widget.active.currency, blurred: widget.blurred)} · '
              '${rule.frequency} · ${rule.participantCount} participating members',
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const Gap(16),
            Text(
              'Members’ Contributions Towards This Pot',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Gap(8),
            for (final peer in peers)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: peer['isMe'] == true
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest,
                    child: Text(
                      (peer['fullName']?.toString() ?? 'M').substring(0, 1),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: peer['isMe'] == true
                            ? colorScheme.onPrimary
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  title: Text(
                    '${peer['fullName'] ?? 'Member'}${peer['isMe'] == true ? ' (You)' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'This period: ${formatKes(peer['periodPaid']?.toString() ?? '0.00', blurred: widget.blurred)} · '
                    'Total: ${formatKes(peer['totalPaid']?.toString() ?? '0.00', blurred: widget.blurred)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Text(
                    peer['status']?.toString() ?? 'PENDING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: switch (peer['status']?.toString()) {
                        'PAID' => const Color(0xFF059669),
                        'PARTIAL' => colorScheme.secondary,
                        'NOT_OPTED_IN' => colorScheme.outline,
                        _ => colorScheme.primary,
                      },
                    ),
                  ),
                ),
              ),
            if (rule.isMerryGoRound && slots.isNotEmpty) ...[
              const Gap(18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Merry-Go-Round & Special Occasion Turns',
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (widget.active.isChair)
                    TextButton.icon(
                      onPressed: _busy
                          ? null
                          : () async {
                              setState(() => _busy = true);
                              try {
                                await ref
                                    .read(chamaSetupRepositoryProvider)
                                    .ballotShuffle(groupId: widget.active.groupId, ruleId: rule.id);
                                _notify('Unpaid member turns ballot-shuffled!');
                              } on Object catch (e) {
                                _notify(
                                  ChamaSetupRepository.extractError(e, 'Ballot shuffle failed'),
                                );
                              } finally {
                                if (mounted) setState(() => _busy = false);
                              }
                            },
                      icon: const Icon(Icons.shuffle_rounded, size: 16),
                      label: const Text('Ballot Shuffle'),
                    ),
                ],
              ),
              if (widget.active.isChair)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _swapFirstSlotId == null
                        ? 'Chair tip: Tap "Swap" on any two unpaid turns to swap their payout order.'
                        : 'Select the second unpaid turn to complete the swap (or tap Cancel).',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.primary),
                  ),
                ),
              for (final slot in slots)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: slot['recipientType'] == 'OCCASION'
                          ? colorScheme.tertiaryContainer
                          : colorScheme.secondaryContainer,
                      child: slot['recipientType'] == 'OCCASION'
                          ? Icon(
                              Icons.celebration_rounded,
                              size: 16,
                              color: colorScheme.onTertiaryContainer,
                            )
                          : Text(
                              '${slot['roundNumber'] ?? ''}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                    ),
                    title: Text(
                      slot['recipientName']?.toString() ?? 'Round Recipient',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${slot['periodLabel'] ?? ''} · '
                      '${formatKes(slot['expectedAmount']?.toString() ?? '0.00', blurred: widget.blurred)} · '
                      '${slot['status'] ?? 'UPCOMING'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: slot['status'] == 'PAID_OUT'
                        ? const Icon(Icons.verified_rounded, color: Color(0xFF059669), size: 20)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.active.isChair)
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () async {
                                          final slotId = slot['id']?.toString() ?? '';
                                          if (slotId.isEmpty) return;
                                          if (_swapFirstSlotId == null) {
                                            setState(() => _swapFirstSlotId = slotId);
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
                                                  ruleId: rule.id,
                                                  slotAId: first,
                                                  slotBId: slotId,
                                                );
                                            _notify('Swapped Merry-Go-Round turns!');
                                          } on Object catch (e) {
                                            _notify(
                                              ChamaSetupRepository.extractError(
                                                e,
                                                'Could not swap turns',
                                              ),
                                            );
                                          } finally {
                                            if (mounted) setState(() => _busy = false);
                                          }
                                        },
                                  child: Text(_swapFirstSlotId == slot['id'] ? 'Cancel' : 'Swap'),
                                ),
                              if (widget.active.isTreasurer)
                                FilledButton.tonal(
                                  onPressed: _busy
                                      ? null
                                      : () async {
                                          final slotId = slot['id']?.toString() ?? '';
                                          if (slotId.isEmpty) return;
                                          setState(() => _busy = true);
                                          try {
                                            await ref
                                                .read(chamaSetupRepositoryProvider)
                                                .disburseSlotPayout(
                                                  groupId: widget.active.groupId,
                                                  ruleId: rule.id,
                                                  slotId: slotId,
                                                );
                                            _notify('Payout posted to double-entry ledger!');
                                          } on Object catch (e) {
                                            _notify(
                                              ChamaSetupRepository.extractError(
                                                e,
                                                'Could not disburse payout',
                                              ),
                                            );
                                          } finally {
                                            if (mounted) setState(() => _busy = false);
                                          }
                                        },
                                  child: const Text('Pay Out'),
                                ),
                            ],
                          ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFA5B4FC), fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

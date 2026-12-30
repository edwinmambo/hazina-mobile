import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/home/presentation/pot_transparency_turns_screen.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const new({this.onJumpToContribute, super.key});

  final VoidCallback? onJumpToContribute;

  Future<void> _openSetupScreen(BuildContext context, {String? groupId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openPotDetail(
    BuildContext context,
    MobileMembership active,
    RulePotItem rule,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PotTransparencyTurnsScreen(active: active, ruleId: rule.id),
      ),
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
          padding: const EdgeInsets.all(20),
          child: HazinaFadeSlide(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        shape: BoxShape.circle,
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Icon(Icons.groups_2_rounded, size: 28, color: colorScheme.primary),
                    ),
                    const Gap(14),
                    Text(
                      'Start or Join a Chama',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(6),
                    Text(
                      'Create a group with your own contribution schedule and rules, or join an existing Chama with an invite code from the top bar.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const Gap(18),
                    FilledButton.icon(
                      onPressed: () => unawaited(_openSetupScreen(context)),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Set Up a New Chama'),
                    ),
                  ],
                ),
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

    final featuredRule = rules.firstOrNull;
    final secondaryRules = rules.length > 1 ? rules.sublist(1) : const <RulePotItem>[];

    return RefreshIndicator(
      onRefresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // 1. Stitch Compact Terracotta Hero Standing Strip
          HazinaFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Contributed',
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          child: Text(
                            formatKes(
                              summary?.totalEquity ?? '0.00',
                              currency: active.currency,
                              blurred: blurred,
                            ),
                            key: ValueKey<bool>(blurred),
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                        const Gap(4),
                        Text(
                          summary?.nextDueDate.isNotEmpty == true
                              ? 'Next due: ${summary!.nextDueDate}'
                              : 'Next due: 5th Monthly',
                          style: TextStyle(color: colorScheme.onPrimaryContainer, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 15,
                              color: colorScheme.onPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${summary?.contributionStreakMonths ?? 0}m streak',
                              style: TextStyle(
                                color: colorScheme.onPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(8),
                      Text(
                        active.enableLoans ? 'Loans active' : 'Savings only',
                        style: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. Stitch Featured Pot Card with Circular Pot Ring & Member Status Strip
          if (featuredRule != null) ...[
            const Gap(20),
            HazinaFadeSlide(
              index: 1,
              child: _FeaturedPotRingCard(
                rule: featuredRule,
                currency: active.currency,
                blurred: blurred,
                onOpenDetails: () => unawaited(_openPotDetail(context, active, featuredRule)),
              ),
            ),
          ] else if (active.isChair) ...[
            const Gap(20),
            HazinaFadeSlide(
              index: 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Define Your Contribution Rules',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Gap(4),
                      Text(
                        'Add a weekly, monthly, yearly, ad-hoc, or custom contribution pot for your members.',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const Gap(12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            unawaited(_openSetupScreen(context, groupId: active.groupId)),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Configure Chama Rules'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // 3. Stitch "Other Active Pots" Interactive Cards
          if (secondaryRules.isNotEmpty) ...[
            const Gap(22),
            HazinaFadeSlide(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Other Active Pots',
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${secondaryRules.length} more',
                        style: textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const Gap(10),
                  for (final rule in secondaryRules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SecondaryPotInteractiveCard(
                        rule: rule,
                        currency: active.currency,
                        blurred: blurred,
                        onTap: () => unawaited(_openPotDetail(context, active, rule)),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // 4. Conditional Active Loan Principal Card (ONLY when Chama offers loans!)
          if (active.enableLoans) ...[
            const Gap(18),
            HazinaFadeSlide(
              index: 3,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Icon(Icons.account_balance_rounded, color: colorScheme.primary),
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
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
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
            ),
          ],

          // 5. Recent Ledger Activity
          const Gap(22),
          HazinaFadeSlide(
            index: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Activity',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (onJumpToContribute != null)
                      TextButton.icon(
                        onPressed: onJumpToContribute,
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                        label: const Text('Contribute'),
                      ),
                  ],
                ),
                const Gap(8),
                if (contributions.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        'No contributions recorded yet — tap Actions below to make your first contribution.',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < contributions.take(10).length; i++) ...[
                          if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                          _RecentContributionRow(
                            item: contributions[i],
                            currency: active.currency,
                            blurred: blurred,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedPotRingCard extends StatelessWidget {
  const new({
    required this.rule,
    required this.currency,
    required this.blurred,
    required this.onOpenDetails,
  });

  final RulePotItem rule;
  final String currency;
  final bool blurred;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final expected = double.tryParse(rule.expectedPerRound) ?? 0;
    final collected = double.tryParse(rule.currentPeriodCollected) ?? 0;
    final progress = expected > 0 ? (collected / expected).clamp(0.0, 1.0) : 0.0;

    final peers =
        (jsonDecode(rule.memberContributionsJson) as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .toList()
          ..sort((a, b) {
            final aMe = a['isMe'] == true ? 0 : 1;
            final bMe = b['isMe'] == true ? 0 : 1;
            return aMe.compareTo(bMe);
          });

    final participatingPeers = peers.where((p) => p['status'] != 'NOT_OPTED_IN').toList();
    final paidPeersCount = participatingPeers.where((p) => p['status'] == 'PAID').length;
    final totalParticipating = participatingPeers.isNotEmpty
        ? participatingPeers.length
        : rule.participantCount;

    final (statusLabel, statusBg, statusFg) = switch (rule.myStatus) {
      'PAID' => ('Paid', AppTheme.successContainer, AppTheme.onSuccessContainer),
      'PARTIAL' => ('Partial', AppTheme.warningContainer, AppTheme.onWarningContainer),
      'NOT_OPTED_IN' => (
        'Not Opted In',
        colorScheme.surfaceContainerHigh,
        colorScheme.onSurfaceVariant,
      ),
      _ => ('Pending', colorScheme.errorContainer, colorScheme.onErrorContainer),
    };

    final participationText = rule.isMandatory
        ? 'Mandatory for All'
        : (rule.isParticipating ? 'Optional (Opted In)' : 'Optional (Tap to Opt In)');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onOpenDetails,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rule.name,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Gap(3),
                        Text(
                          '${formatKes(rule.amount, currency: currency, blurred: blurred)} / '
                          '${rule.displayFrequency} · $participationText',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Gap(8),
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
              const Gap(18),

              // Circular SVG-style Pot Ring + Standing Metrics
              Row(
                children: [
                  AnimatedCircularPotRing(
                    progress: progress,
                    paidCount: paidPeersCount,
                    totalCount: totalParticipating,
                  ),
                  const Gap(18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Group pot collected',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const Gap(2),
                        Text(
                          '${formatKes(rule.currentPeriodCollected, currency: currency, blurred: blurred)} of '
                          '${formatKes(rule.expectedPerRound, currency: currency, blurred: blurred)}',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                        const Gap(10),
                        Text(
                          'My standing',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const Gap(2),
                        Text(
                          '${formatKes(rule.myPeriodContributed, currency: currency, blurred: blurred)} ($statusLabel)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: rule.myStatus == 'PAID' ? AppTheme.success : colorScheme.primary,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Peer Status Avatar Strip (matching Stitch MemberHomeOptionB.html)
              if (peers.isNotEmpty) ...[
                const Gap(16),
                Divider(height: 1, color: colorScheme.outlineVariant),
                const Gap(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Members this round',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'See all ${peers.length}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const Gap(10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final peer in peers.take(5)) Expanded(child: _PeerAvatarChip(peer: peer)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PeerAvatarChip extends StatelessWidget {
  const new({required this.peer});

  final Map<String, dynamic> peer;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMe = peer['isMe'] == true;
    final fullName = peer['fullName']?.toString() ?? 'Member';
    final firstName = fullName.split(' ').first;
    final status = peer['status']?.toString() ?? 'PENDING';

    final (bg, fg, border) = switch (status) {
      'PAID' => (
        AppTheme.successContainer,
        AppTheme.onSuccessContainer,
        isMe ? Border.all(color: AppTheme.success, width: 2) : null,
      ),
      'PARTIAL' => (
        AppTheme.warningContainer,
        AppTheme.onWarningContainer,
        Border.all(color: AppTheme.warning, width: 2),
      ),
      'NOT_OPTED_IN' => (colorScheme.surfaceContainerHighest, colorScheme.onSurfaceVariant, null),
      _ => (colorScheme.errorContainer, colorScheme.onErrorContainer, null),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle, border: border),
          child: Text(
            isMe ? 'You' : _initials(fullName),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isMe ? (status == 'PAID' ? 'Paid' : 'You') : firstName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: isMe ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SecondaryPotInteractiveCard extends StatelessWidget {
  const new({
    required this.rule,
    required this.currency,
    required this.blurred,
    required this.onTap,
  });

  final RulePotItem rule;
  final String currency;
  final bool blurred;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final expected = double.tryParse(rule.expectedPerRound) ?? 0;
    final collected = double.tryParse(rule.currentPeriodCollected) ?? 0;
    final pct = expected > 0 ? ((collected / expected).clamp(0.0, 1.0) * 100).round() : 0;

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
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
                    Text(
                      rule.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${formatKes(rule.amount, currency: currency, blurred: blurred)} / '
                      '${rule.displayFrequency} · '
                      '${rule.isMandatory ? 'Mandatory for All' : 'Optional'}',
                      style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'My standing: ${formatKes(rule.myTotalContributed, currency: currency, blurred: blurred)} · '
                      'Pot $pct%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentContributionRow extends StatelessWidget {
  const new({required this.item, required this.currency, required this.blurred});

  final ContributionItem item;
  final String currency;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.memberName,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.periodMonth} · ${item.category} · ${item.paymentMethod}',
                  style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatKes(item.amount, currency: currency, blurred: blurred),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              const SizedBox(height: 4),
              SyncStatusBadge(status: item.syncStatus),
            ],
          ),
        ],
      ),
    );
  }
}

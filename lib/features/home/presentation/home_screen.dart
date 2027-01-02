import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/home/presentation/pot_transparency_turns_screen.dart';
import 'package:flutter_starter/features/reports/hazina_pdf_service.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:flutter_starter/shared/widgets/hazina_privacy_text.dart';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final brightness = theme.brightness;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    if (active == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: HazinaFadeSlide(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HazinaLogoMark(size: 56),
                    const Gap(16),
                    Text(
                      'Start or Join a Chama',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Gap(8),
                    Text(
                      'Create a Chama with your own contribution schedule and rules, or tap the top bar to join an existing Chama with an invite code.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const Gap(22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: () => unawaited(_openSetupScreen(context)),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Set Up a New Chama'),
                      ),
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
    final overview = ref.watch(activeGroupOverviewProvider(active.groupId)).value;
    final rules = ref.watch(groupRulesStreamProvider(active.groupId)).value ?? const [];
    final members = ref.watch(groupMembersStreamProvider(active.groupId)).value ?? const [];
    final contributions =
        ref.watch(groupContributionsStreamProvider(active.groupId)).value ?? const [];

    final featuredRule = rules.firstOrNull;
    final secondaryRules = rules.length > 1 ? rules.sublist(1) : const <RulePotItem>[];
    final myFullName = (auth.user?.fullName ?? '').trim().toLowerCase();
    final myContributions = contributions
        .where(
          (c) =>
              c.id.startsWith('local-') ||
              (myFullName.isNotEmpty && c.memberName.trim().toLowerCase() == myFullName),
        )
        .toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 34),
        children: [
          // 1. High-Contrast Hero Balance Card with MySafaricom-style Eye Blur Toggle
          HazinaFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppTheme.heroGradient(brightness),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: brightness == Brightness.dark
                      ? AppTheme.mercuryHairlineDark
                      : AppTheme.mercuryNightRaised,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Flexible(
                              child: Text(
                                'Total Contributed',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.mercuryPeriwinkle,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // MySafaricom-style inline balance privacy blur toggle
                            Material(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => unawaited(
                                  ref.read(privacyBlurControllerProvider.notifier).toggle(),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        blurred
                                            ? Icons.visibility_rounded
                                            : Icons.visibility_off_outlined,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        blurred ? 'Show' : 'Hide',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.24),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 15,
                                color: AppTheme.warmGoldAccent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${summary?.contributionStreakMonths ?? 0}m streak',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(10),
                  HazinaMoneyText(
                    amount: summary?.totalEquity ?? '0.00',
                    currency: active.currency,
                    blurred: blurred,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 31,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  const Gap(12),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          summary?.nextDueDate.isNotEmpty == true
                              ? 'Next due: ${summary!.nextDueDate}'
                              : 'Next due: 5th Monthly',
                          style: const TextStyle(
                            color: AppTheme.mercuryFog,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          active.enableLoans ? 'Loans active' : 'Savings only',
                          style: const TextStyle(
                            color: AppTheme.warmGoldAccent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onJumpToContribute != null) ...[
                    const Gap(16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.mercuryNight,
                        ),
                        onPressed: onJumpToContribute,
                        icon: const Icon(Icons.send_to_mobile_rounded, size: 18),
                        label: const Text('Contribute via M-Pesa'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 1B. Treasurer Telemetry & Hidden Transaction Costs Card (Treasurer Only)
          if (active.isTreasurer) ...[
            const Gap(20),
            HazinaFadeSlide(
              index: 1,
              child: _TreasurerTelemetryCard(
                active: active,
                overview: overview,
                rules: rules,
                members: members,
                blurred: blurred,
              ),
            ),
          ],

          // 2. Featured Pot Card with Circular Pot Ring & High-Contrast Member Strip
          if (featuredRule != null) ...[
            const Gap(22),
            HazinaFadeSlide(
              index: 2,
              child: _FeaturedPotRingCard(
                rule: featuredRule,
                currency: active.currency,
                blurred: blurred,
                onOpenDetails: () => unawaited(_openPotDetail(context, active, featuredRule)),
              ),
            ),
          ] else if (active.isChair) ...[
            const Gap(22),
            HazinaFadeSlide(
              index: 2,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Define Your Contribution Rules',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Gap(6),
                      Text(
                        'Add a weekly, monthly, yearly, ad-hoc, or custom contribution pot for your members.',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const Gap(14),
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

          // 3. Other Active Pots
          if (secondaryRules.isNotEmpty) ...[
            const Gap(24),
            HazinaFadeSlide(
              index: 3,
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
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const Gap(12),
                  for (final rule in secondaryRules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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

          // 4. Conditional Active Loan Principal Card
          if (active.enableLoans) ...[
            const Gap(20),
            HazinaFadeSlide(
              index: 4,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Icon(Icons.account_balance_rounded, color: colorScheme.primary),
                      ),
                      const Gap(14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Active Loan Principal',
                              style: textTheme.labelMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Gap(2),
                            HazinaMoneyText(
                              amount: summary?.activeLoanPrincipal ?? '0.00',
                              currency: active.currency,
                              blurred: blurred,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if ((double.tryParse(summary?.unpaidFines ?? '0') ?? 0) > 0)
                        HazinaPrivacyBlur(
                          blurred: blurred,
                          child: Chip(
                            label: Text(
                              'Fines: ${formatKes(summary!.unpaidFines, currency: active.currency)}',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // 5. My Contributions (This Round | This Year) + 1-Tap Passbook PDF
          const Gap(24),
          HazinaFadeSlide(
            index: 5,
            child: _MyContributionsSection(
              user: auth.user,
              active: active,
              summary: summary,
              myContributions: myContributions,
              blurred: blurred,
            ),
          ),
        ],
      ),
    );
  }
}

class _MyContributionsSection extends StatefulWidget {
  const new({
    required this.user,
    required this.active,
    required this.summary,
    required this.myContributions,
    required this.blurred,
  });

  final MobileUserProfile? user;
  final MobileMembership active;
  final MemberSummaryItem? summary;
  final List<ContributionItem> myContributions;
  final bool blurred;

  @override
  State<_MyContributionsSection> createState() => _MyContributionsSectionState();
}

class _MyContributionsSectionState extends State<_MyContributionsSection> {
  String _scope = 'ROUND';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentMonth = currentPeriodMonth();
    final currentYear = currentMonth.substring(0, 4);

    final filtered = widget.myContributions.where((c) {
      if (_scope == 'ROUND') {
        return c.periodMonth == currentMonth;
      }
      return c.periodMonth.startsWith(currentYear);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                'My Contributions',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (widget.user != null)
                TextButton.icon(
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => unawaited(
                    HazinaPdfService.shareMemberPassbookPdf(
                      user: widget.user!,
                      membership: widget.active,
                      summary: widget.summary,
                      myContributions: widget.myContributions,
                    ),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                  label: const Text('Passbook PDF'),
                ),
            ],
          ),
        ),
        const Gap(8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ROUND', label: Text('This Round')),
              ButtonSegment(value: 'YEAR', label: Text('This Year')),
            ],
            selected: {_scope},
            onSelectionChanged: (sel) => setState(() => _scope = sel.first),
          ),
        ),
        const Gap(12),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                _scope == 'ROUND'
                    ? 'No personal contributions logged for this round ($currentMonth) yet. Switch to "This Year" to view your earlier payments.'
                    : 'No personal contributions recorded in $currentYear yet — tap Contribute above to make your first payment.',
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < filtered.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                  _RecentContributionRow(
                    item: filtered[i],
                    currency: widget.active.currency,
                    blurred: widget.blurred,
                    isMine: true,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Dedicated Treasurer Telemetry Card with Collection Velocity, 1-Tap WhatsApp
/// Broadcast (opens Treasurer's own WhatsApp), General Meeting PDF Report, and
/// a Hidden/Collapsible Transfer Transaction Cost drawer.
class _TreasurerTelemetryCard extends StatefulWidget {
  const new({
    required this.active,
    required this.overview,
    required this.rules,
    required this.members,
    required this.blurred,
  });

  final MobileMembership active;
  final GroupOverviewItem? overview;
  final List<RulePotItem> rules;
  final List<MemberItem> members;
  final bool blurred;

  @override
  State<_TreasurerTelemetryCard> createState() => _TreasurerTelemetryCardState();
}

class _TreasurerTelemetryCardState extends State<_TreasurerTelemetryCard> {
  bool _showHiddenCosts = false;

  Future<void> _shareTreasurerBroadcast() async {
    if (widget.rules.isEmpty) return;
    final sections = <String>['*${widget.active.groupName} · Treasurer Collection Update*'];
    for (final r in widget.rules) {
      if (r.whatsappSummary.trim().isNotEmpty) {
        sections.add(r.whatsappSummary.trim());
      } else {
        sections.add(
          '• ${r.name}: ${formatKes(r.currentPeriodCollected, currency: widget.active.currency)} / '
          '${formatKes(r.expectedPerRound, currency: widget.active.currency)}',
        );
      }
    }
    final opened = await HazinaExternalLauncher.openWhatsApp(message: sections.join('\n\n'));
    if (!mounted) return;
    HazinaIslandNotification.show(
      context,
      title: opened ? 'Opening WhatsApp...' : 'Treasurer WhatsApp update copied!',
      subtitle: 'Pick your Chama WhatsApp group to send',
      icon: Icons.share_rounded,
    );
  }

  Future<void> _exportTreasurerPdf() async {
    await HazinaPdfService.shareTreasurerCycleReportPdf(
      membership: widget.active,
      overview: widget.overview,
      rules: widget.rules,
      members: widget.members,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    var totalExpected = 0.0;
    var totalCollected = 0.0;
    var pendingMembers = 0;
    for (final r in widget.rules) {
      totalExpected += double.tryParse(r.expectedPerRound) ?? 0;
      totalCollected += double.tryParse(r.currentPeriodCollected) ?? 0;
      final peers = (jsonDecode(r.memberContributionsJson) as List<dynamic>)
          .whereType<Map<String, dynamic>>();
      pendingMembers += peers
          .where((p) => p['status'] != 'NOT_OPTED_IN' && p['status'] != 'PAID')
          .length;
    }
    final velocityPct = totalExpected > 0
        ? ((totalCollected / totalExpected) * 100).clamp(0, 100).round()
        : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.insights_rounded, size: 20, color: colorScheme.primary),
                      const Gap(8),
                      Flexible(
                        child: Text(
                          'Treasurer Telemetry',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (widget.rules.isNotEmpty)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                          onPressed: () => unawaited(_shareTreasurerBroadcast()),
                          icon: const Icon(Icons.chat_rounded, size: 15),
                          label: const Text('WhatsApp'),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                        onPressed: () => unawaited(_exportTreasurerPdf()),
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 15),
                        label: const Text('AGM PDF'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Gap(14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Liquid Pool',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        HazinaMoneyText(
                          amount: widget.overview?.poolBalance ?? '0.00',
                          currency: widget.active.currency,
                          blurred: widget.blurred,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Collection Rate',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$velocityPct% · $pendingMembers pending',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const Gap(12),
            // Discreet / Hidden Transaction Cost Drawer
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _showHiddenCosts = !_showHiddenCosts),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      _showHiddenCosts ? Icons.visibility_off_outlined : Icons.receipt_long_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const Gap(6),
                    Expanded(
                      child: Text(
                        _showHiddenCosts
                            ? 'Hide payout & transfer transaction costs'
                            : 'View hidden transfer & M-Pesa transaction costs',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      _showHiddenCosts ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: _showHiddenCosts
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Cumulative Transfer & M-Pesa Fees',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Logged automatically when disbursing payouts',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            HazinaMoneyText(
                              amount: widget.overview?.operatingExpenses ?? '0.00',
                              currency: widget.active.currency,
                              blurred: widget.blurred,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.primary,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final brightness = theme.brightness;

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

    final statusLabel = switch (rule.myStatus) {
      'PAID' => 'Paid',
      'PARTIAL' => 'Partial',
      'NOT_OPTED_IN' => 'Not Joined',
      _ => 'Pending',
    };
    final (statusBg, statusFg, statusBorder) = AppTheme.statusColors(rule.myStatus, brightness);

    final participationText = rule.isMandatory
        ? 'Mandatory'
        : (rule.isParticipating ? 'Accepted (Optional)' : 'Optional · Tap to Accept');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onOpenDetails,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        const Gap(4),
                        HazinaPrivacyBlur(
                          blurred: blurred,
                          child: Text(
                            '${formatKes(rule.amount, currency: currency)} / '
                            '${rule.displayFrequency} · $participationText',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
                      border: Border.all(color: statusBorder.withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusFg,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(18),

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
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(2),
                        HazinaPrivacyBlur(
                          blurred: blurred,
                          child: Text(
                            '${formatKes(rule.currentPeriodCollected, currency: currency)} of '
                            '${formatKes(rule.expectedPerRound, currency: currency)}',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                        const Gap(10),
                        Text(
                          'My standing',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(2),
                        HazinaPrivacyBlur(
                          blurred: blurred,
                          child: Text(
                            '${formatKes(rule.myPeriodContributed, currency: currency)} ($statusLabel)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: rule.myStatus == 'PAID' ? statusFg : colorScheme.primary,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'See all ${peers.length}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMe = peer['isMe'] == true;
    final fullName = peer['fullName']?.toString() ?? 'Member';
    final firstName = fullName.split(' ').first;
    final status = peer['status']?.toString() ?? 'PENDING';

    final (bg, fg, borderColor) = AppTheme.statusColors(status, theme.brightness);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(
              color: isMe ? fg : borderColor.withValues(alpha: 0.6),
              width: isMe ? 2 : 1.2,
            ),
          ),
          child: Text(
            isMe ? 'You' : _initials(fullName),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          isMe ? (status == 'PAID' ? 'Paid' : 'You') : firstName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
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
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    HazinaPrivacyBlur(
                      blurred: blurred,
                      child: Text(
                        '${formatKes(rule.amount, currency: currency)} / '
                        '${rule.displayFrequency} · '
                        '${rule.isMandatory ? 'Mandatory' : 'Optional'}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    HazinaPrivacyBlur(
                      blurred: blurred,
                      child: Text(
                        'My standing: ${formatKes(rule.myTotalContributed, currency: currency)} · '
                        'Pot $pct%',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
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
  const new({
    required this.item,
    required this.currency,
    required this.blurred,
    required this.isMine,
  });

  final ContributionItem item;
  final String currency;
  final bool blurred;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showOwnPending = isMine && item.syncStatus != 'synced';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.memberName,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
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
              HazinaMoneyText(
                amount: item.amount,
                currency: currency,
                blurred: blurred,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              if (showOwnPending) ...[
                const SizedBox(height: 4),
                Text(
                  item.syncStatus == 'failed' ? 'Retry needed' : 'Sending...',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: item.syncStatus == 'failed' ? colorScheme.error : colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

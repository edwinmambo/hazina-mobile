import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/shared/widgets/sparkline_card.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final blurred = ref.watch(privacyBlurControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (active == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Join or create a Chama using the top bar to view your savings ledger.'),
        ),
      );
    }

    final summaryAsync = ref.watch(activeMemberSummaryProvider(active.groupId));
    final contributionsAsync = ref.watch(groupContributionsStreamProvider(active.groupId));

    final summary = summaryAsync.value;
    final contributions = contributionsAsync.value ?? const [];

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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B3B36), Color(0xFF0F766E)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'My Total Savings & Welfare',
                      style: TextStyle(color: Color(0xFFCCFBF1), fontSize: 13),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFFFFF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: Color(0xFFFDE047),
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
                const Gap(8),
                Text(
                  formatKes(
                    summary?.totalEquity ?? '0.00',
                    currency: active.currency,
                    blurred: blurred,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Gap(14),
                Row(
                  children: [
                    Expanded(
                      child: _HeroMetric(
                        label: 'Shares (3000)',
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
              ],
            ),
          ),
          const Gap(14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: colorScheme.onSecondaryContainer,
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
          if (sparklinePoints.isNotEmpty) ...[
            const Gap(14),
            SparklineCard(
              points: sparklinePoints,
              monthlyTarget: double.tryParse(summary?.monthlyContributionTarget ?? '5000') ?? 5000,
              currentMonthPaid: summary?.currentMonthPaid ?? false,
              blurred: blurred,
            ),
          ],
          const Gap(18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chama Contribution Feed',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(item.memberName, style: const TextStyle(fontWeight: FontWeight.w600)),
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
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      SyncStatusBadge(status: item.syncStatus),
                    ],
                  ),
                ),
              ),
        ],
      ),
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
        Text(label, style: const TextStyle(color: Color(0xFF99F6E4), fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

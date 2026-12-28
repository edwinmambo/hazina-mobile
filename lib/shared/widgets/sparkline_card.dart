import 'dart:math';

import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class SparklinePoint {
  const new({required this.periodMonth, required this.amount});

  final String periodMonth;
  final double amount;
}

class SparklineCard extends StatelessWidget {
  const new({
    required this.points,
    required this.monthlyTarget,
    required this.currentMonthPaid,
    required this.blurred,
    super.key,
  });

  final List<SparklinePoint> points;
  final double monthlyTarget;
  final bool currentMonthPaid;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxVal = points.fold<double>(
      max(monthlyTarget, 1000),
      (prev, el) => max(prev, el.amount),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '6-Month Savings Momentum',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Gap(2),
                      Text(
                        'Monthly target: ${formatKes(monthlyTarget.toStringAsFixed(2), blurred: blurred)}',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: currentMonthPaid
                        ? const Color(0xFFD1FAE5)
                        : colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    currentMonthPaid ? 'Month Goal Met' : 'Due This Month',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: currentMonthPaid
                          ? const Color(0xFF065F46)
                          : colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(16),
            SizedBox(
              height: 112,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final pt in points)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: (pt.amount / maxVal).clamp(0.08, 1.0),
                                  child: Container(
                                    width: 22,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          colorScheme.primary,
                                          colorScheme.primary.withValues(alpha: 0.65),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Gap(6),
                            Text(
                              _shortMonth(pt.periodMonth),
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortMonth(String period) {
    final parts = period.split('-');
    if (parts.length < 2) return period;
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final idx = (int.tryParse(parts[1]) ?? 1).clamp(1, 12) - 1;
    return names[idx];
  }
}

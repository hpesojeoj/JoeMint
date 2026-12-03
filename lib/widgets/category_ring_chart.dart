import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

class CategoryRingChart extends StatelessWidget {
  const CategoryRingChart({
    super.key,
    required this.totals,
    required this.totalAmount,
    required this.centerLabel,
  });

  final Map<ExpenseCategory, double> totals;
  final double totalAmount;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(210, 210),
            painter: _RingPainter(
              totals: totals,
              totalAmount: totalAmount,
              trackColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total Spent',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                centerLabel,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.totals,
    required this.totalAmount,
    required this.trackColor,
  });

  final Map<ExpenseCategory, double> totals;
  final double totalAmount;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 22.0;
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (totalAmount <= 0 || totals.isEmpty) return;

    final entries = totals.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final gap = entries.length > 1 ? 0.08 : 0.0;
    var startAngle = -math.pi / 2;

    for (final entry in entries) {
      final fraction = entry.value / totalAmount;
      final sweep = (fraction * math.pi * 2) - gap;
      if (sweep <= 0.02) {
        startAngle += fraction * math.pi * 2;
        continue;
      }

      final paint = Paint()
        ..color = entry.key.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle + gap / 2, sweep, false, paint);
      startAngle += fraction * math.pi * 2;
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.totalAmount != totalAmount ||
        oldDelegate.totals != totals ||
        oldDelegate.trackColor != trackColor;
  }
}

class SevenDayBarChart extends StatelessWidget {
  const SevenDayBarChart({
    super.key,
    required this.expenses,
    required this.currencySymbol,
  });

  final List<Expense> expenses;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();

    final days = List.generate(7, (index) {
      final date = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - index));
      final sum = expenses
          .where((e) => DateUtils.isSameDay(e.date, date))
          .fold(0.0, (acc, e) => acc + e.amount);
      return (date: date, sum: sum);
    });

    final maxVal = days.fold<double>(
      1.0,
      (prev, item) => item.sum > prev ? item.sum : prev,
    );

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: days.map((item) {
          final isToday = DateUtils.isSameDay(item.date, now);
          final ratio = (item.sum / maxVal).clamp(0.0, 1.0);
          final barHeight = 14 + (ratio * 86);

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (item.sum > 0)
                  Text(
                    '$currencySymbol${item.sum >= 100 ? item.sum.toStringAsFixed(0) : item.sum.toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: isToday
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  width: 24,
                  height: item.sum > 0 ? barHeight : 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: isToday
                          ? [scheme.primary, scheme.tertiary]
                          : item.sum > 0
                              ? [
                                  scheme.primary.withValues(alpha: 0.45),
                                  scheme.secondary.withValues(alpha: 0.65),
                                ]
                              : [
                                  scheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                                  scheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                                ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  DateFormat('E').format(item.date).substring(0, 2),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                    color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';

/// Compact 7-day meal activity bar strip displayed on the Home Dashboard.
class WeeklyActivityStrip extends StatelessWidget {
  final List<MapEntry<DateTime, int>> dailyCounts;
  final int dailyGoal;
  final ValueChanged<DateTime>? onDayTap;

  const WeeklyActivityStrip({
    super.key,
    required this.dailyCounts,
    this.dailyGoal = 4,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxCount = dailyCounts.fold<int>(
      dailyGoal,
      (prev, entry) => entry.value > prev ? entry.value : prev,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Weekly Meal Activity',
                style: textTheme.titleMedium,
              ),
              const Spacer(),
              Text(
                'Goal: $dailyGoal/day',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: dailyCounts.map((entry) {
              final day = entry.key;
              final count = entry.value;
              final isToday = DateTimeUtils.isSameDay(day, DateTimeUtils.today);
              final fraction = maxCount == 0 ? 0.0 : (count / maxCount).clamp(0.0, 1.0);
              final barHeight = count == 0 ? 6.0 : (14.0 + fraction * 48.0);
              final metGoal = count >= dailyGoal && count > 0;

              return Expanded(
                child: InkWell(
                  onTap: onDayTap != null ? () => onDayTap!(day) : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '$count',
                          style: textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? colorScheme.primary
                                : (count > 0
                                    ? colorScheme.onSurface
                                    : colorScheme.onSurfaceVariant),
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          width: 22,
                          height: barHeight,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: count == 0
                                ? ColorUtils.withAlphaFactor(
                                    colorScheme.onSurfaceVariant,
                                    0.18,
                                  )
                                : metGoal || isToday
                                    ? colorScheme.primary
                                    : ColorUtils.withAlphaFactor(
                                        colorScheme.primary,
                                        0.52,
                                      ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: isToday
                              ? BoxDecoration(
                                  color: ColorUtils.withAlphaFactor(
                                    colorScheme.primary,
                                    0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                )
                              : null,
                          child: Text(
                            DateTimeUtils.formatShortWeekday(day).substring(0, 1),
                            style: textTheme.labelSmall?.copyWith(
                              color: isToday
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                              fontWeight:
                                  isToday ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

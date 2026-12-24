import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../services/meal_analytics_service.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import 'horizontal_meal_flow.dart';

/// Card displaying a single day's meal sequence along with pattern highlights:
/// - Horizontal meal order
/// - Missing core meal categories
/// - Repeated meals across the selected period
/// - Timing shifts compared to personal baseline
class DayPatternCard extends StatelessWidget {
  final DayPatternAnalysis analysis;
  final VoidCallback? onOpenDayTimeline;
  final ValueChanged<Meal>? onMealTap;
  final VoidCallback? onAddMealForDay;

  const DayPatternCard({
    super.key,
    required this.analysis,
    this.onOpenDayTimeline,
    this.onMealTap,
    this.onAddMealForDay,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final notableShifts =
        analysis.timingShifts.where((s) => s.isNotable).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header row
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      DateTimeUtils.formatFriendlyDay(analysis.date).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      DateTimeUtils.formatMediumDate(analysis.date),
                      style: textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: ColorUtils.withAlphaFactor(colorScheme.primary, 0.11),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${analysis.meals.length} ${analysis.meals.length == 1 ? 'meal' : 'meals'}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              if (onOpenDayTimeline != null && analysis.hasMeals) ...<Widget>[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Open vertical timeline',
                  onPressed: onOpenDayTimeline,
                  icon: Icon(
                    Icons.timeline_rounded,
                    color: colorScheme.primary,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          if (!analysis.hasMeals)
            Row(
              children: <Widget>[
                Icon(
                  Icons.event_busy_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No meals logged on this day.',
                    style: textTheme.bodyMedium,
                  ),
                ),
                if (onAddMealForDay != null)
                  TextButton.icon(
                    onPressed: onAddMealForDay,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Log'),
                  ),
              ],
            )
          else ...<Widget>[
            // Horizontal visual meal flow
            HorizontalMealFlow(
              meals: analysis.meals,
              onMealTap: onMealTap,
            ),
            const SizedBox(height: 12),

            // Plain-text sequence strip for instant reading
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                analysis.sequenceSummary,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Pattern insights pills (missing categories, repeats, timing shifts)
            if (analysis.hasMissingCore ||
                analysis.hasRepeatedFoods ||
                notableShifts.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  ...analysis.missingCoreCategories.map(
                    (cat) => _PatternTag(
                      icon: Icons.remove_circle_outline_rounded,
                      label: 'Missed ${cat.label}',
                      color: const Color(0xFFD9480F),
                    ),
                  ),
                  ...analysis.repeatedFoods.take(2).map(
                    (food) => _PatternTag(
                      icon: Icons.repeat_rounded,
                      label: 'Repeated: $food',
                      color: const Color(0xFF7048E8),
                    ),
                  ),
                  ...notableShifts.map(
                    (shift) => _PatternTag(
                      icon: shift.deltaMinutes > 0
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      label:
                          '${shift.category.shortLabel} ${DateTimeUtils.formatTimingShift(shift.deltaMinutes)}',
                      color: const Color(0xFF1971C2),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PatternTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _PatternTag({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ColorUtils.withAlphaFactor(color, 0.11),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: ColorUtils.withAlphaFactor(color, 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

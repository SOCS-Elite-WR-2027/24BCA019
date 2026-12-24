import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import 'meal_image_widget.dart';

/// Scrollable horizontal meal sequence visualization.
///
/// Renders meals in chronological order connected with arrows:
/// e.g. `7:00 AM` → `Breakfast` → `12:30 PM` → `Lunch` → `7:30 PM` → `Dinner`
class HorizontalMealFlow extends StatelessWidget {
  final List<Meal> meals;
  final ValueChanged<Meal>? onMealTap;
  final bool compact;

  const HorizontalMealFlow({
    super.key,
    required this.meals,
    this.onMealTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (meals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No meals recorded for this day yet.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    final sorted = List<Meal>.from(meals)..sort(Meal.compareChronological);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List<Widget>.generate(sorted.length * 2 - 1, (index) {
          if (index.isOdd) {
            final prev = sorted[index ~/ 2];
            final next = sorted[(index ~/ 2) + 1];
            final gapMinutes =
                next.minutesSinceMidnight - prev.minutesSinceMidnight;
            final gapHours = gapMinutes ~/ 60;
            final gapLabel = gapMinutes <= 0
                ? ''
                : gapHours >= 1
                    ? '${gapHours}h${gapMinutes % 60 > 0 ? ' ${gapMinutes % 60}m' : ''}'
                    : '${gapMinutes}m';

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (gapLabel.isNotEmpty && !compact) ...<Widget>[
                    Text(
                      gapLabel,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: compact ? 10 : 14,
                        height: 2,
                        color: ColorUtils.withAlphaFactor(
                          colorScheme.primary,
                          0.45,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: compact ? 14 : 16,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          final meal = sorted[index ~/ 2];
          return _FlowNode(
            meal: meal,
            compact: compact,
            onTap: onMealTap != null ? () => onMealTap!(meal) : null,
          );
        }),
      ),
    );
  }
}

class _FlowNode extends StatelessWidget {
  final Meal meal;
  final bool compact;
  final VoidCallback? onTap;

  const _FlowNode({
    required this.meal,
    required this.compact,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catColor = meal.category.color;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: BoxConstraints(
            minWidth: compact ? 104 : 124,
            maxWidth: compact ? 142 : 168,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 11,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? ColorUtils.withAlphaFactor(catColor, 0.16)
                : meal.category.softColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: ColorUtils.withAlphaFactor(catColor, 0.35),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  MealImageWidget(
                    imagePath: meal.imagePath,
                    category: meal.category,
                    size: compact ? 22 : 26,
                    borderRadius: 8,
                    iconSize: compact ? 13 : 15,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      DateTimeUtils.formatTimeString(meal.time),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 10.5 : 11.5,
                        fontWeight: FontWeight.w800,
                        color: catColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                meal.category.shortLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!compact) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  meal.foodName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

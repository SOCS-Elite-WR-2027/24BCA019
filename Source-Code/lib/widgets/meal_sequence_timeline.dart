import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../utils/app_theme.dart';
import '../utils/color_utils.dart';
import '../utils/date_time_utils.dart';
import 'meal_image_widget.dart';

/// Vertical chronological timeline displaying a single day's meals with
/// category nodes, connecting lines, arrows, gap labels, and optional photos.
class MealSequenceTimeline extends StatelessWidget {
  final List<Meal> meals;
  final ValueChanged<Meal>? onMealTap;
  final ValueChanged<Meal>? onDeleteMeal;

  const MealSequenceTimeline({
    super.key,
    required this.meals,
    this.onMealTap,
    this.onDeleteMeal,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = List<Meal>.from(meals)..sort(Meal.compareChronological);

    return Column(
      children: List<Widget>.generate(sorted.length, (index) {
        final meal = sorted[index];
        final isFirst = index == 0;
        final isLast = index == sorted.length - 1;
        final prevMeal = isFirst ? null : sorted[index - 1];
        final nextMeal = isLast ? null : sorted[index + 1];

        return _TimelineRow(
          meal: meal,
          isFirst: isFirst,
          isLast: isLast,
          gapFromPrev: prevMeal != null
              ? DateTimeUtils.formatGap(
                  prevMeal.minutesSinceMidnight,
                  meal.minutesSinceMidnight,
                )
              : null,
          nextCategoryColor: nextMeal?.category.color,
          onTap: onMealTap != null ? () => onMealTap!(meal) : null,
          onDelete: onDeleteMeal != null ? () => onDeleteMeal!(meal) : null,
        );
      }),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final Meal meal;
  final bool isFirst;
  final bool isLast;
  final String? gapFromPrev;
  final Color? nextCategoryColor;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _TimelineRow({
    required this.meal,
    required this.isFirst,
    required this.isLast,
    required this.gapFromPrev,
    required this.nextCategoryColor,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final catColor = meal.category.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Left time column
          SizedBox(
            width: 72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                if (gapFromPrev != null) const SizedBox(height: 18),
                const SizedBox(height: 14),
                Text(
                  DateTimeUtils.formatTimeString(meal.time),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: catColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meal.category.shortLabel,
                  textAlign: TextAlign.right,
                  style: textTheme.labelSmall?.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Connecting vertical line + category dot + downward arrow
          SizedBox(
            width: 30,
            child: Column(
              children: <Widget>[
                if (!isFirst)
                  Container(
                    width: 2.5,
                    height: 18,
                    color: ColorUtils.withAlphaFactor(catColor, 0.35),
                  )
                else
                  const SizedBox(height: 12),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isDark
                        ? ColorUtils.withAlphaFactor(catColor, 0.25)
                        : meal.category.softColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: catColor, width: 2.2),
                  ),
                  child: Icon(
                    meal.category.icon,
                    size: 14,
                    color: catColor,
                  ),
                ),
                if (!isLast) ...<Widget>[
                  Expanded(
                    child: Container(
                      width: 2.5,
                      color: ColorUtils.withAlphaFactor(
                        nextCategoryColor ?? catColor,
                        0.38,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: ColorUtils.withAlphaFactor(
                      nextCategoryColor ?? catColor,
                      0.85,
                    ),
                  ),
                ] else
                  const SizedBox(height: 16),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Right content card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (gapFromPrev != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ColorUtils.withAlphaFactor(
                            colorScheme.primary,
                            0.10,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          gapFromPrev!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(16),
                      child: Ink(
                        padding: const EdgeInsets.all(13),
                        decoration: AppTheme.cardDecoration(
                          context,
                          radius: 16,
                          borderColor: ColorUtils.withAlphaFactor(catColor, 0.25),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            MealImageWidget(
                              imagePath: meal.imagePath,
                              category: meal.category,
                              size: 46,
                              borderRadius: 12,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    meal.category.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: catColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    meal.foodName,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  if (meal.description.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 3),
                                    Text(
                                      meal.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                  if (meal.notes != null &&
                                      meal.notes!.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 5),
                                    Row(
                                      children: <Widget>[
                                        Icon(
                                          Icons.sticky_note_2_outlined,
                                          size: 13,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            meal.notes!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.labelSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (onDelete != null)
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                tooltip: 'Delete meal',
                                visualDensity: VisualDensity.compact,
                                onPressed: onDelete,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

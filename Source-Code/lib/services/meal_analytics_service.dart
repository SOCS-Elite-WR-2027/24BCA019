import 'package:flutter/foundation.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../utils/date_time_utils.dart';

/// Represents a frequently consumed food and how often it was recorded.
@immutable
class FoodFrequency {
  final String foodName;
  final int count;
  final MealCategory primaryCategory;

  const FoodFrequency({
    required this.foodName,
    required this.count,
    required this.primaryCategory,
  });
}

/// Captures a single meal timing difference compared to the user's average.
@immutable
class TimingShift {
  final MealCategory category;
  final int mealMinutes;
  final double baselineMinutes;

  const TimingShift({
    required this.category,
    required this.mealMinutes,
    required this.baselineMinutes,
  });

  int get deltaMinutes => (mealMinutes - baselineMinutes).round();

  bool get isNotable => deltaMinutes.abs() >= 30;
}

/// Detailed pattern breakdown for a single calendar day.
@immutable
class DayPatternAnalysis {
  final DateTime date;
  final List<Meal> meals; // Always sorted chronologically.
  final List<MealCategory> missingCoreCategories;
  final List<String> repeatedFoods;
  final List<TimingShift> timingShifts;
  final String sequenceSummary;

  const DayPatternAnalysis({
    required this.date,
    required this.meals,
    required this.missingCoreCategories,
    required this.repeatedFoods,
    required this.timingShifts,
    required this.sequenceSummary,
  });

  bool get hasMeals => meals.isNotEmpty;
  bool get hasMissingCore => missingCoreCategories.isNotEmpty;
  bool get hasRepeatedFoods => repeatedFoods.isNotEmpty;
  bool get hasNotableShift => timingShifts.any((s) => s.isNotable);
}

/// Aggregated analytics snapshot powering charts and dashboard insights.
@immutable
class MealAnalyticsSummary {
  final int totalMeals;
  final int activeDays;
  final int currentStreakDays;
  final double averageMealsPerDay;
  final double? avgBreakfastMinutes;
  final double? avgLunchMinutes;
  final double? avgDinnerMinutes;
  final Map<MealCategory, int> categoryCounts;
  final List<FoodFrequency> topFoods;
  final List<MapEntry<DateTime, int>> dailyCountsLast7Days;
  final List<MapEntry<DateTime, int>> dailyCountsLast14Days;
  final double consistencyScore; // 0.0 to 100.0
  final List<String> insights;

  const MealAnalyticsSummary({
    required this.totalMeals,
    required this.activeDays,
    required this.currentStreakDays,
    required this.averageMealsPerDay,
    required this.avgBreakfastMinutes,
    required this.avgLunchMinutes,
    required this.avgDinnerMinutes,
    required this.categoryCounts,
    required this.topFoods,
    required this.dailyCountsLast7Days,
    required this.dailyCountsLast14Days,
    required this.consistencyScore,
    required this.insights,
  });
}

/// Pure Dart analytics and multi-day meal pattern comparison engine.
class MealAnalyticsService {
  const MealAnalyticsService._();

  static const List<MealCategory> coreCategories = <MealCategory>[
    MealCategory.breakfast,
    MealCategory.lunch,
    MealCategory.dinner,
  ];

  /// Groups meals by normalized date key ("yyyy-MM-dd"), sorted chronologically inside each day.
  static Map<String, List<Meal>> groupMealsByDate(List<Meal> meals) {
    final grouped = <String, List<Meal>>{};
    for (final meal in meals) {
      grouped.putIfAbsent(meal.dateKey, () => <Meal>[]).add(meal);
    }
    for (final list in grouped.values) {
      list.sort(Meal.compareChronological);
    }
    return grouped;
  }

  /// Computes average minutes since midnight for a given [category].
  static double? averageTimeForCategory(
    List<Meal> meals,
    MealCategory category,
  ) {
    final matches = meals.where((m) => m.category == category).toList();
    if (matches.isEmpty) return null;
    final total = matches.fold<int>(0, (sum, m) => sum + m.minutesSinceMidnight);
    return total / matches.length;
  }

  /// Computes a baseline average time map for all categories.
  static Map<MealCategory, double> categoryAverageTimes(List<Meal> meals) {
    final result = <MealCategory, double>{};
    for (final category in MealCategory.values) {
      final avg = averageTimeForCategory(meals, category);
      if (avg != null) {
        result[category] = avg;
      }
    }
    return result;
  }

  /// Builds pattern analysis for every day within [days] (newest first by default).
  static List<DayPatternAnalysis> analyzeDays({
    required List<DateTime> days,
    required List<Meal> allMeals,
    bool newestFirst = true,
  }) {
    final grouped = groupMealsByDate(allMeals);
    final baselines = categoryAverageTimes(allMeals);

    // Count food occurrences across the selected window to detect repeated foods.
    final windowFoodCounts = <String, int>{};
    final selectedKeys = days.map(DateTimeUtils.toDateKey).toSet();
    for (final meal in allMeals) {
      if (selectedKeys.contains(meal.dateKey)) {
        final key = meal.foodName.trim().toLowerCase();
        if (key.isNotEmpty) {
          windowFoodCounts[key] = (windowFoodCounts[key] ?? 0) + 1;
        }
      }
    }

    final sortedDays = List<DateTime>.from(days)
      ..sort((a, b) => newestFirst ? b.compareTo(a) : a.compareTo(b));

    return sortedDays.map((day) {
      final key = DateTimeUtils.toDateKey(day);
      final dayMeals = List<Meal>.from(grouped[key] ?? const <Meal>[])
        ..sort(Meal.compareChronological);

      final presentCategories = dayMeals.map((m) => m.category).toSet();
      final missingCore = coreCategories
          .where((cat) => !presentCategories.contains(cat))
          .toList();

      // Foods eaten either twice on the same day or repeatedly across the window.
      final repeatedSet = <String>{};
      final todayFoodCounts = <String, int>{};
      for (final meal in dayMeals) {
        final normalized = meal.foodName.trim().toLowerCase();
        todayFoodCounts[normalized] = (todayFoodCounts[normalized] ?? 0) + 1;
        if ((windowFoodCounts[normalized] ?? 0) >= 2 && days.length > 1) {
          repeatedSet.add(meal.foodName.trim());
        } else if ((todayFoodCounts[normalized] ?? 0) >= 2) {
          repeatedSet.add(meal.foodName.trim());
        }
      }

      // Compute timing shifts relative to overall baseline for each core category.
      final timingShifts = <TimingShift>[];
      for (final meal in dayMeals) {
        if (!meal.category.isCoreMeal) continue;
        final baseline = baselines[meal.category];
        if (baseline != null &&
            allMeals.where((m) => m.category == meal.category).length >= 2) {
          timingShifts.add(
            TimingShift(
              category: meal.category,
              mealMinutes: meal.minutesSinceMidnight,
              baselineMinutes: baseline,
            ),
          );
        }
      }

      final summary = dayMeals.isEmpty
          ? 'No meals logged'
          : dayMeals
              .map((m) =>
                  '${DateTimeUtils.formatTimeString(m.time)} ${m.category.shortLabel}')
              .join(' → ');

      return DayPatternAnalysis(
        date: DateTimeUtils.dateOnly(day),
        meals: dayMeals,
        missingCoreCategories: missingCore,
        repeatedFoods: repeatedSet.toList(),
        timingShifts: timingShifts,
        sequenceSummary: summary,
      );
    }).toList();
  }

  /// Computes a full analytics summary for the Analytics & Home screens.
  static MealAnalyticsSummary buildSummary(
    List<Meal> allMeals, {
    DateTime? referenceDate,
  }) {
    final today = DateTimeUtils.dateOnly(referenceDate ?? DateTime.now());
    final grouped = groupMealsByDate(allMeals);

    final categoryCounts = <MealCategory, int>{
      for (final cat in MealCategory.values) cat: 0,
    };
    final foodCounts = <String, int>{};
    final foodDisplayNames = <String, String>{};
    final foodCategory = <String, MealCategory>{};

    for (final meal in allMeals) {
      categoryCounts[meal.category] = (categoryCounts[meal.category] ?? 0) + 1;
      final normalized = meal.foodName.trim().toLowerCase();
      if (normalized.isNotEmpty) {
        foodCounts[normalized] = (foodCounts[normalized] ?? 0) + 1;
        foodDisplayNames.putIfAbsent(normalized, () => meal.foodName.trim());
        foodCategory.putIfAbsent(normalized, () => meal.category);
      }
    }

    final topFoods = foodCounts.entries
        .map(
          (entry) => FoodFrequency(
            foodName: foodDisplayNames[entry.key] ?? entry.key,
            count: entry.value,
            primaryCategory: foodCategory[entry.key] ?? MealCategory.breakfast,
          ),
        )
        .toList()
      ..sort((a, b) {
        final cmp = b.count.compareTo(a.count);
        return cmp != 0 ? cmp : a.foodName.compareTo(b.foodName);
      });

    final last7Days = DateTimeUtils.daysInRange(
      today.subtract(const Duration(days: 6)),
      today,
    );
    final last14Days = DateTimeUtils.daysInRange(
      today.subtract(const Duration(days: 13)),
      today,
    );

    final dailyCounts7 = last7Days
        .map((d) => MapEntry(d, grouped[DateTimeUtils.toDateKey(d)]?.length ?? 0))
        .toList();
    final dailyCounts14 = last14Days
        .map((d) => MapEntry(d, grouped[DateTimeUtils.toDateKey(d)]?.length ?? 0))
        .toList();

    final activeDays = grouped.length;
    final currentStreakDays = _computeCurrentStreak(grouped, today);
    final avgPerDay = activeDays == 0 ? 0.0 : allMeals.length / activeDays;

    final avgBreakfast =
        averageTimeForCategory(allMeals, MealCategory.breakfast);
    final avgLunch = averageTimeForCategory(allMeals, MealCategory.lunch);
    final avgDinner = averageTimeForCategory(allMeals, MealCategory.dinner);

    final consistencyScore = _computeConsistencyScore(grouped, last7Days);
    final insights = _generateInsights(
      allMeals: allMeals,
      avgBreakfast: avgBreakfast,
      avgLunch: avgLunch,
      avgDinner: avgDinner,
      topFoods: topFoods,
      consistencyScore: consistencyScore,
      dailyCounts7: dailyCounts7,
    );

    return MealAnalyticsSummary(
      totalMeals: allMeals.length,
      activeDays: activeDays,
      currentStreakDays: currentStreakDays,
      averageMealsPerDay: avgPerDay,
      avgBreakfastMinutes: avgBreakfast,
      avgLunchMinutes: avgLunch,
      avgDinnerMinutes: avgDinner,
      categoryCounts: categoryCounts,
      topFoods: topFoods.take(6).toList(),
      dailyCountsLast7Days: dailyCounts7,
      dailyCountsLast14Days: dailyCounts14,
      consistencyScore: consistencyScore,
      insights: insights,
    );
  }

  /// Counts consecutive active days ending today (or yesterday if today is empty).
  static int _computeCurrentStreak(
    Map<String, List<Meal>> grouped,
    DateTime today,
  ) {
    var cursor = today;
    if ((grouped[DateTimeUtils.toDateKey(cursor)]?.isEmpty ?? true)) {
      cursor = today.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while ((grouped[DateTimeUtils.toDateKey(cursor)]?.isNotEmpty ?? false)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Scores consistency (0–100) based on days logged, core meal coverage, and timing steadiness.
  static double _computeConsistencyScore(
    Map<String, List<Meal>> grouped,
    List<DateTime> last7Days,
  ) {
    final activeRecent = last7Days
        .where((d) => (grouped[DateTimeUtils.toDateKey(d)]?.isNotEmpty ?? false))
        .toList();
    if (activeRecent.isEmpty) return 0;

    // 1. Logging frequency (40 points)
    final frequencyScore = (activeRecent.length / 7.0) * 40.0;

    // 2. Core meal coverage across active days (40 points)
    double coverageSum = 0;
    for (final day in activeRecent) {
      final cats = grouped[DateTimeUtils.toDateKey(day)]!
          .map((m) => m.category)
          .toSet();
      final coreCount = coreCategories.where(cats.contains).length;
      coverageSum += coreCount / coreCategories.length;
    }
    final coverageScore = (coverageSum / activeRecent.length) * 40.0;

    // 3. Timing steadiness across core meals (20 points)
    final activeMeals = activeRecent
        .expand((d) => grouped[DateTimeUtils.toDateKey(d)] ?? const <Meal>[])
        .toList();
    double spreadPenalty = 0;
    int categoriesChecked = 0;
    for (final cat in coreCategories) {
      final times = activeMeals
          .where((m) => m.category == cat)
          .map((m) => m.minutesSinceMidnight)
          .toList();
      if (times.length >= 2) {
        final minT = times.reduce((a, b) => a < b ? a : b);
        final maxT = times.reduce((a, b) => a > b ? a : b);
        final spread = maxT - minT; // minutes
        spreadPenalty += (spread / 180.0).clamp(0.0, 1.0);
        categoriesChecked++;
      }
    }
    final timingScore = categoriesChecked == 0
        ? 14.0
        : (1.0 - (spreadPenalty / categoriesChecked)) * 20.0;

    return (frequencyScore + coverageScore + timingScore).clamp(0.0, 100.0);
  }

  static List<String> _generateInsights({
    required List<Meal> allMeals,
    required double? avgBreakfast,
    required double? avgLunch,
    required double? avgDinner,
    required List<FoodFrequency> topFoods,
    required double consistencyScore,
    required List<MapEntry<DateTime, int>> dailyCounts7,
  }) {
    if (allMeals.isEmpty) {
      return const <String>[
        'Start logging your meals to unlock eating habit insights and timing trends.',
      ];
    }

    final insights = <String>[];

    final activeThisWeek = dailyCounts7.where((e) => e.value > 0).length;
    insights.add(
      'You logged meals on $activeThisWeek of the last 7 days with a ${consistencyScore.round()}% pattern consistency score.',
    );

    if (avgBreakfast != null && avgDinner != null) {
      final windowMinutes = (avgDinner - avgBreakfast).round();
      if (windowMinutes > 0) {
        final hours = windowMinutes ~/ 60;
        final mins = windowMinutes % 60;
        insights.add(
          'Your average eating window from Breakfast to Dinner spans ${hours}h ${mins}m (${DateTimeUtils.formatMinutesSinceMidnight(avgBreakfast)} to ${DateTimeUtils.formatMinutesSinceMidnight(avgDinner)}).',
        );
      }
    } else if (avgLunch != null) {
      insights.add(
        'Your average Lunch time is ${DateTimeUtils.formatMinutesSinceMidnight(avgLunch)}.',
      );
    }

    if (topFoods.isNotEmpty && topFoods.first.count >= 2) {
      insights.add(
        '"${topFoods.first.foodName}" is your most repeated meal (${topFoods.first.count} times recorded).',
      );
    }

    final dinnerMeals =
        allMeals.where((m) => m.category == MealCategory.dinner).toList();
    final lateDinners =
        dinnerMeals.where((m) => m.minutesSinceMidnight >= 21 * 60).length;
    if (lateDinners > 0) {
      insights.add(
        '$lateDinners recorded dinner${lateDinners == 1 ? '' : 's'} occurred at or after 9:00 PM.',
      );
    }

    return insights;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mealflow/models/meal.dart';
import 'package:mealflow/models/meal_category.dart';
import 'package:mealflow/services/meal_analytics_service.dart';
import 'package:mealflow/utils/date_time_utils.dart';
import 'package:mealflow/utils/validators.dart';

void main() {
  group('Meal model serialization & sorting', () {
    test('round-trips through JSON without data loss', () {
      final original = Meal(
        id: 'm1',
        foodName: 'Oats & Berry Bowl',
        category: MealCategory.breakfast,
        date: DateTime(2026, 12, 24),
        time: '07:45',
        description: 'Rolled oats with blueberries',
        imagePath: '/tmp/oats.jpg',
        notes: 'Energizing',
        createdAt: DateTime(2026, 12, 24, 7, 50),
      );

      final decoded = Meal.fromJson(original.toJson());
      expect(decoded, equals(original));
      expect(decoded.dateKey, '2026-12-24');
      expect(decoded.minutesSinceMidnight, 7 * 60 + 45);
    });

    test('sorts meals chronologically by date and time', () {
      final dinner = Meal(
        id: '3',
        foodName: 'Dinner',
        category: MealCategory.dinner,
        date: DateTime(2026, 12, 24),
        time: '20:00',
        createdAt: DateTime(2026, 12, 24, 20, 0),
      );
      final breakfast = Meal(
        id: '1',
        foodName: 'Breakfast',
        category: MealCategory.breakfast,
        date: DateTime(2026, 12, 24),
        time: '07:30',
        createdAt: DateTime(2026, 12, 24, 7, 30),
      );
      final earlierDay = Meal(
        id: '0',
        foodName: 'Previous Dinner',
        category: MealCategory.dinner,
        date: DateTime(2026, 12, 23),
        time: '19:30',
        createdAt: DateTime(2026, 12, 23, 19, 30),
      );
      final lunch = Meal(
        id: '2',
        foodName: 'Lunch',
        category: MealCategory.lunch,
        date: DateTime(2026, 12, 24),
        time: '13:00',
        createdAt: DateTime(2026, 12, 24, 13, 0),
      );

      final list = <Meal>[dinner, breakfast, earlierDay, lunch]
        ..sort(Meal.compareChronological);
      expect(list.map((m) => m.id).toList(), <String>['0', '1', '2', '3']);
    });

    test('copyWith can clear notes and imagePath', () {
      final meal = Meal(
        id: 'm1',
        foodName: 'Salad',
        category: MealCategory.lunch,
        date: DateTime(2026, 12, 24),
        time: '12:30',
        imagePath: '/img.png',
        notes: 'Fresh',
        createdAt: DateTime(2026, 12, 24, 12, 30),
      );

      final cleared = meal.copyWith(clearImagePath: true, clearNotes: true);
      expect(cleared.imagePath, isNull);
      expect(cleared.notes, isNull);
    });
  });

  group('MealAnalyticsService', () {
    test('detects missing core categories, repeats, and average meal times', () {
      final day1 = DateTime(2026, 12, 22);
      final day2 = DateTime(2026, 12, 23);

      final meals = <Meal>[
        Meal(
          id: 'a',
          foodName: 'Oats Bowl',
          category: MealCategory.breakfast,
          date: day1,
          time: '07:00',
          createdAt: day1,
        ),
        Meal(
          id: 'b',
          foodName: 'Rice & Dal',
          category: MealCategory.lunch,
          date: day1,
          time: '13:00',
          createdAt: day1,
        ),
        Meal(
          id: 'c',
          foodName: 'Soup',
          category: MealCategory.dinner,
          date: day1,
          time: '19:30',
          createdAt: day1,
        ),
        // Day 2 skips breakfast and repeats Rice & Dal
        Meal(
          id: 'd',
          foodName: 'Rice & Dal',
          category: MealCategory.lunch,
          date: day2,
          time: '13:30',
          createdAt: day2,
        ),
        Meal(
          id: 'e',
          foodName: 'Pasta',
          category: MealCategory.dinner,
          date: day2,
          time: '21:00',
          createdAt: day2,
        ),
      ];

      final analyses = MealAnalyticsService.analyzeDays(
        days: <DateTime>[day1, day2],
        allMeals: meals,
      );

      // Newest first => day2 is index 0
      final day2Analysis = analyses.first;
      expect(
        day2Analysis.missingCoreCategories,
        contains(MealCategory.breakfast),
      );
      expect(day2Analysis.repeatedFoods, contains('Rice & Dal'));

      final summary = MealAnalyticsService.buildSummary(
        meals,
        referenceDate: day2,
      );
      expect(summary.totalMeals, 5);
      expect(summary.activeDays, 2);
      expect(summary.avgBreakfastMinutes, 7 * 60);
      expect(summary.avgLunchMinutes, 13 * 60 + 15);
      expect(summary.avgDinnerMinutes, 20 * 60 + 15);
      expect(summary.topFoods.first.foodName, 'Rice & Dal');
      expect(summary.topFoods.first.count, 2);
      expect(summary.currentStreakDays, 2);
    });
  });

  group('DateTimeUtils & Validators', () {
    test('formats durations and validates food names', () {
      expect(DateTimeUtils.formatGap(420, 750), '5h 30m gap');
      expect(DateTimeUtils.formatTimeString('07:30'), '7:30 AM');
      expect(DateTimeUtils.formatTimeString('19:05'), '7:05 PM');
      expect(Validators.validateFoodName(''), isNotNull);
      expect(Validators.validateFoodName('A'), isNotNull);
      expect(Validators.validateFoodName('Avocado Toast'), isNull);
    });
  });
}

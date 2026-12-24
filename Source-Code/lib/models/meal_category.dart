import 'package:flutter/material.dart';

/// Represents the seven chronological meal categories tracked in MealFlow.
enum MealCategory {
  earlyMorning,
  breakfast,
  midMorningSnack,
  lunch,
  eveningSnack,
  dinner,
  lateNightSnack,
}

extension MealCategoryX on MealCategory {
  /// Stable string key used for local database persistence.
  String get storageKey {
    switch (this) {
      case MealCategory.earlyMorning:
        return 'early_morning';
      case MealCategory.breakfast:
        return 'breakfast';
      case MealCategory.midMorningSnack:
        return 'mid_morning_snack';
      case MealCategory.lunch:
        return 'lunch';
      case MealCategory.eveningSnack:
        return 'evening_snack';
      case MealCategory.dinner:
        return 'dinner';
      case MealCategory.lateNightSnack:
        return 'late_night_snack';
    }
  }

  /// Full display label shown in forms, cards, and analytics.
  String get label {
    switch (this) {
      case MealCategory.earlyMorning:
        return 'Early Morning';
      case MealCategory.breakfast:
        return 'Breakfast';
      case MealCategory.midMorningSnack:
        return 'Mid-Morning Snack';
      case MealCategory.lunch:
        return 'Lunch';
      case MealCategory.eveningSnack:
        return 'Evening Snack';
      case MealCategory.dinner:
        return 'Dinner';
      case MealCategory.lateNightSnack:
        return 'Late-Night Snack';
    }
  }

  /// Short label ideal for horizontal meal sequence chips and charts.
  String get shortLabel {
    switch (this) {
      case MealCategory.earlyMorning:
        return 'Early';
      case MealCategory.breakfast:
        return 'Breakfast';
      case MealCategory.midMorningSnack:
        return 'Mid Snack';
      case MealCategory.lunch:
        return 'Lunch';
      case MealCategory.eveningSnack:
        return 'Eve Snack';
      case MealCategory.dinner:
        return 'Dinner';
      case MealCategory.lateNightSnack:
        return 'Late Snack';
    }
  }

  /// Material icon representing the meal category.
  IconData get icon {
    switch (this) {
      case MealCategory.earlyMorning:
        return Icons.wb_twilight_rounded;
      case MealCategory.breakfast:
        return Icons.free_breakfast_rounded;
      case MealCategory.midMorningSnack:
        return Icons.apple_rounded;
      case MealCategory.lunch:
        return Icons.lunch_dining_rounded;
      case MealCategory.eveningSnack:
        return Icons.local_cafe_rounded;
      case MealCategory.dinner:
        return Icons.dinner_dining_rounded;
      case MealCategory.lateNightSnack:
        return Icons.nights_stay_rounded;
    }
  }

  /// Distinct, accessible accent color for visual timeline scanning.
  Color get color {
    switch (this) {
      case MealCategory.earlyMorning:
        return const Color(0xFF0CA678); // Mint emerald
      case MealCategory.breakfast:
        return const Color(0xFFE67700); // Warm amber
      case MealCategory.midMorningSnack:
        return const Color(0xFF5C940D); // Fresh lime olive
      case MealCategory.lunch:
        return const Color(0xFF087F5B); // Primary emerald
      case MealCategory.eveningSnack:
        return const Color(0xFF9C36B5); // Berry plum
      case MealCategory.dinner:
        return const Color(0xFF1971C2); // Deep slate blue
      case MealCategory.lateNightSnack:
        return const Color(0xFF495057); // Charcoal slate
    }
  }

  /// Soft background tint for chips and category badges (light theme).
  Color get softColor {
    switch (this) {
      case MealCategory.earlyMorning:
        return const Color(0xFFE6FCF5);
      case MealCategory.breakfast:
        return const Color(0xFFFFF4E6);
      case MealCategory.midMorningSnack:
        return const Color(0xFFF4FCE3);
      case MealCategory.lunch:
        return const Color(0xFFE3F5EE);
      case MealCategory.eveningSnack:
        return const Color(0xFFF8F0FC);
      case MealCategory.dinner:
        return const Color(0xFFE7F5FF);
      case MealCategory.lateNightSnack:
        return const Color(0xFFF1F3F5);
    }
  }

  /// Suggested default hour/minute when a user picks this category.
  TimeOfDay get suggestedTime {
    switch (this) {
      case MealCategory.earlyMorning:
        return const TimeOfDay(hour: 6, minute: 30);
      case MealCategory.breakfast:
        return const TimeOfDay(hour: 8, minute: 0);
      case MealCategory.midMorningSnack:
        return const TimeOfDay(hour: 11, minute: 0);
      case MealCategory.lunch:
        return const TimeOfDay(hour: 13, minute: 0);
      case MealCategory.eveningSnack:
        return const TimeOfDay(hour: 17, minute: 0);
      case MealCategory.dinner:
        return const TimeOfDay(hour: 20, minute: 0);
      case MealCategory.lateNightSnack:
        return const TimeOfDay(hour: 22, minute: 0);
    }
  }

  /// Core daily meal categories highlighted when detecting missed meals.
  bool get isCoreMeal =>
      this == MealCategory.breakfast ||
      this == MealCategory.lunch ||
      this == MealCategory.dinner;

  static MealCategory fromStorageKey(String? key) {
    for (final category in MealCategory.values) {
      if (category.storageKey == key || category.name == key) {
        return category;
      }
    }
    return MealCategory.breakfast;
  }
}

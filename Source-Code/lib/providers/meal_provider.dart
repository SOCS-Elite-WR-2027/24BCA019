import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../services/local_storage_service.dart';
import '../services/meal_analytics_service.dart';
import '../services/sample_data_service.dart';
import '../utils/date_time_utils.dart';

/// Central state manager for meals, CRUD persistence, sorting, and analytics.
class MealProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final Uuid _uuid = const Uuid();

  List<Meal> _meals = <Meal>[];
  bool _isLoading = false;
  String? _errorMessage;

  MealProvider(this._storage);

  List<Meal> get allMeals => List<Meal>.unmodifiable(_meals);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMeals => _meals.isNotEmpty;

  /// Loads meals from Hive and optionally seeds realistic sample records once.
  Future<void> initialize({required bool shouldSeedSampleData}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _meals = _storage.loadMeals();
      if (_meals.isEmpty && shouldSeedSampleData) {
        final sampleMeals = SampleDataService.generateSampleMeals();
        await _storage.saveMeals(sampleMeals);
        _meals = List<Meal>.from(sampleMeals)..sort(Meal.compareChronological);
      }
    } catch (e) {
      _errorMessage = 'Failed to load meal records: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adds a new meal entry and persists it immediately to Hive.
  Future<Meal> addMeal({
    required String foodName,
    required MealCategory category,
    required DateTime date,
    required String time,
    String description = '',
    String? imagePath,
    String? notes,
  }) async {
    final meal = Meal(
      id: _uuid.v4(),
      foodName: foodName.trim(),
      category: category,
      date: DateTimeUtils.dateOnly(date),
      time: time,
      description: description.trim(),
      imagePath: (imagePath != null && imagePath.trim().isNotEmpty)
          ? imagePath.trim()
          : null,
      notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      createdAt: DateTime.now(),
    );

    try {
      await _storage.saveMeal(meal);
      _meals.add(meal);
      _meals.sort(Meal.compareChronological);
      _errorMessage = null;
      notifyListeners();
      return meal;
    } catch (e) {
      _errorMessage = 'Could not save meal: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Updates an existing meal entry and re-sorts chronologically.
  Future<void> updateMeal(Meal updated) async {
    try {
      await _storage.saveMeal(updated);
      final idx = _meals.indexWhere((m) => m.id == updated.id);
      if (idx != -1) {
        _meals[idx] = updated;
      } else {
        _meals.add(updated);
      }
      _meals.sort(Meal.compareChronological);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not update meal: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Deletes a single meal entry permanently.
  Future<void> deleteMeal(String id) async {
    try {
      await _storage.deleteMeal(id);
      _meals.removeWhere((m) => m.id == id);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not delete meal: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Removes every stored meal record permanently.
  Future<void> clearAllMeals() async {
    try {
      await _storage.clearAllMeals();
      _meals = <Meal>[];
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not clear meal records: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Loads sample multi-day meals into the database (appending without deleting).
  Future<void> loadSampleData({bool replaceExisting = false}) async {
    try {
      if (replaceExisting) {
        await _storage.clearAllMeals();
        _meals = <Meal>[];
      }
      final samples = SampleDataService.generateSampleMeals();
      await _storage.saveMeals(samples);
      _meals = <Meal>[..._meals, ...samples]..sort(Meal.compareChronological);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not load sample data: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Returns chronologically sorted meals recorded on [date].
  List<Meal> mealsForDate(DateTime date) {
    final targetKey = DateTimeUtils.toDateKey(date);
    return _meals.where((m) => m.dateKey == targetKey).toList()
      ..sort(Meal.compareChronological);
  }

  /// Returns chronologically sorted meals for today.
  List<Meal> get todayMeals => mealsForDate(DateTimeUtils.today);

  /// Returns most recently recorded meals (newest date/time first).
  List<Meal> recentMeals({int limit = 6}) {
    final sorted = List<Meal>.from(_meals)
      ..sort((a, b) => Meal.compareChronological(b, a));
    return sorted.take(limit).toList();
  }

  /// Filters meals by text query (food name, description, or notes) and optional category.
  List<Meal> searchMeals(String query, {MealCategory? category}) {
    final q = query.trim().toLowerCase();
    final filtered = _meals.where((meal) {
      if (category != null && meal.category != category) return false;
      if (q.isEmpty) return true;
      return meal.foodName.toLowerCase().contains(q) ||
          meal.description.toLowerCase().contains(q) ||
          (meal.notes?.toLowerCase().contains(q) ?? false) ||
          meal.category.label.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => Meal.compareChronological(b, a));
    return filtered;
  }

  /// Current consecutive-day meal logging streak.
  int get currentStreakDays => analyticsSummary.currentStreakDays;

  /// Maps normalized date keys to meal counts (ideal for Calendar badges).
  Map<String, int> get mealCountsByDate {
    final map = <String, int>{};
    for (final meal in _meals) {
      map[meal.dateKey] = (map[meal.dateKey] ?? 0) + 1;
    }
    return map;
  }

  /// Set of normalized dates containing at least one meal.
  Set<String> get datesWithMeals => _meals.map((m) => m.dateKey).toSet();

  /// Number of meals logged on each day of the trailing 7-day window.
  List<MapEntry<DateTime, int>> get weeklyActivity {
    final today = DateTimeUtils.today;
    final days = DateTimeUtils.daysInRange(
      today.subtract(const Duration(days: 6)),
      today,
    );
    final counts = mealCountsByDate;
    return days
        .map((d) => MapEntry(d, counts[DateTimeUtils.toDateKey(d)] ?? 0))
        .toList();
  }

  /// Builds multi-day pattern comparison analyses for the given list of [days].
  List<DayPatternAnalysis> patternAnalysesForDays(
    List<DateTime> days, {
    bool newestFirst = true,
  }) {
    return MealAnalyticsService.analyzeDays(
      days: days,
      allMeals: _meals,
      newestFirst: newestFirst,
    );
  }

  /// Computes a full analytics summary reflecting current meal state.
  MealAnalyticsSummary get analyticsSummary =>
      MealAnalyticsService.buildSummary(_meals);

  /// Clears any transient error message after it has been displayed.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}

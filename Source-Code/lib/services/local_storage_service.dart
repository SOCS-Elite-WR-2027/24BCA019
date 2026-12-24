import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal.dart';
import '../models/user_settings.dart';

/// Handles all permanent offline storage using Hive.
///
/// Meals are persisted as JSON strings inside a `Box<String>`, avoiding
/// build_runner codegen while guaranteeing full compatibility on Android,
/// iOS, Desktop, and Web (IndexedDB).
class LocalStorageService {
  static const String _mealsBoxName = 'mealflow_meals';
  static const String _settingsBoxName = 'mealflow_settings';
  static const String _settingsKey = 'user_settings';

  Box<String>? _mealsBox;
  Box<String>? _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _mealsBox = await Hive.openBox<String>(_mealsBoxName);
    _settingsBox = await Hive.openBox<String>(_settingsBoxName);
  }

  Box<String> get _requireMealsBox {
    final box = _mealsBox;
    if (box == null || !box.isOpen) {
      throw StateError('LocalStorageService must be initialized before use.');
    }
    return box;
  }

  Box<String> get _requireSettingsBox {
    final box = _settingsBox;
    if (box == null || !box.isOpen) {
      throw StateError('LocalStorageService must be initialized before use.');
    }
    return box;
  }

  /// Loads every stored meal record sorted chronologically.
  List<Meal> loadMeals() {
    final box = _requireMealsBox;
    final meals = <Meal>[];
    for (final raw in box.values) {
      try {
        meals.add(Meal.fromJson(raw));
      } catch (_) {
        // Skip corrupted entries gracefully instead of crashing the app.
      }
    }
    meals.sort(Meal.compareChronological);
    return meals;
  }

  Future<void> saveMeal(Meal meal) async {
    await _requireMealsBox.put(meal.id, meal.toJson());
  }

  Future<void> saveMeals(List<Meal> meals) async {
    final map = <String, String>{
      for (final meal in meals) meal.id: meal.toJson(),
    };
    await _requireMealsBox.putAll(map);
  }

  Future<void> deleteMeal(String id) async {
    await _requireMealsBox.delete(id);
  }

  Future<void> clearAllMeals() async {
    await _requireMealsBox.clear();
  }

  UserSettings loadSettings() {
    final raw = _requireSettingsBox.get(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const UserSettings();
    }
    try {
      return UserSettings.fromJson(raw);
    } catch (_) {
      return const UserSettings();
    }
  }

  Future<void> saveSettings(UserSettings settings) async {
    await _requireSettingsBox.put(_settingsKey, settings.toJson());
  }
}

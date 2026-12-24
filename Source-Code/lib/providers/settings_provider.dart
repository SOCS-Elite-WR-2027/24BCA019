import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../services/local_storage_service.dart';

/// Manages user profile details, daily meal target, and theme mode.
class SettingsProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  UserSettings _settings = const UserSettings();

  SettingsProvider(this._storage);

  UserSettings get settings => _settings;
  String get userName => _settings.userName;
  String get userBio => _settings.userBio;
  int get dailyMealGoal => _settings.dailyMealGoal;
  bool get isDarkMode => _settings.darkMode;
  bool get hasSeededSampleData => _settings.hasSeededSampleData;

  ThemeMode get themeMode =>
      _settings.darkMode ? ThemeMode.dark : ThemeMode.light;

  void load() {
    _settings = _storage.loadSettings();
    notifyListeners();
  }

  Future<void> markSampleDataSeeded() async {
    _settings = _settings.copyWith(hasSeededSampleData: true);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    _settings = _settings.copyWith(darkMode: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setDailyMealGoal(int goal) async {
    _settings = _settings.copyWith(dailyMealGoal: goal.clamp(1, 10));
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String userName,
    required String userBio,
  }) async {
    _settings = _settings.copyWith(
      userName: userName.trim().isEmpty ? 'Alex' : userName.trim(),
      userBio: userBio.trim(),
    );
    await _storage.saveSettings(_settings);
    notifyListeners();
  }
}

import 'dart:convert';

/// Stores user profile details and persisted MealFlow preferences.
class UserSettings {
  final String userName;
  final String userBio;
  final int dailyMealGoal;
  final bool darkMode;
  final bool hasSeededSampleData;

  const UserSettings({
    this.userName = 'Alex',
    this.userBio = 'Building mindful daily eating habits',
    this.dailyMealGoal = 4,
    this.darkMode = false,
    this.hasSeededSampleData = false,
  });

  UserSettings copyWith({
    String? userName,
    String? userBio,
    int? dailyMealGoal,
    bool? darkMode,
    bool? hasSeededSampleData,
  }) {
    return UserSettings(
      userName: userName ?? this.userName,
      userBio: userBio ?? this.userBio,
      dailyMealGoal: dailyMealGoal ?? this.dailyMealGoal,
      darkMode: darkMode ?? this.darkMode,
      hasSeededSampleData: hasSeededSampleData ?? this.hasSeededSampleData,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userName': userName,
      'userBio': userBio,
      'dailyMealGoal': dailyMealGoal,
      'darkMode': darkMode,
      'hasSeededSampleData': hasSeededSampleData,
    };
  }

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      userName: (map['userName'] as String?) ?? 'Alex',
      userBio: (map['userBio'] as String?) ?? 'Building mindful daily eating habits',
      dailyMealGoal: ((map['dailyMealGoal'] as num?)?.toInt() ?? 4).clamp(1, 10),
      darkMode: (map['darkMode'] as bool?) ?? false,
      hasSeededSampleData: (map['hasSeededSampleData'] as bool?) ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory UserSettings.fromJson(String source) =>
      UserSettings.fromMap(jsonDecode(source) as Map<String, dynamic>);
}

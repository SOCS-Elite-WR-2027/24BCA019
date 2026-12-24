import 'dart:convert';
import 'package:flutter/material.dart';
import 'meal_category.dart';

/// Immutable model representing a single recorded meal entry.
class Meal {
  final String id;
  final String foodName;
  final MealCategory category;

  /// Normalized calendar date stored at local midnight (YYYY-MM-DD).
  final DateTime date;

  /// Time of day stored in 24-hour "HH:mm" format (e.g., "07:30", "19:45").
  final String time;
  final String description;
  final String? imagePath;
  final String? notes;
  final DateTime createdAt;

  const Meal({
    required this.id,
    required this.foodName,
    required this.category,
    required this.date,
    required this.time,
    this.description = '',
    this.imagePath,
    this.notes,
    required this.createdAt,
  });

  /// Returns a [DateTime] combining [date] and [time] for exact chronological sorting.
  DateTime get dateTime {
    final tod = timeOfDay;
    return DateTime(date.year, date.month, date.day, tod.hour, tod.minute);
  }

  /// Parses [time] ("HH:mm") into a [TimeOfDay].
  TimeOfDay get timeOfDay {
    final parts = time.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 12) : 12;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
    );
  }

  /// Total minutes elapsed since midnight (0–1439) for time averaging & sorting.
  int get minutesSinceMidnight {
    final tod = timeOfDay;
    return tod.hour * 60 + tod.minute;
  }

  /// Normalized day key in "yyyy-MM-dd" format.
  String get dateKey {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Meal copyWith({
    String? id,
    String? foodName,
    MealCategory? category,
    DateTime? date,
    String? time,
    String? description,
    String? imagePath,
    bool clearImagePath = false,
    String? notes,
    bool clearNotes = false,
    DateTime? createdAt,
  }) {
    return Meal(
      id: id ?? this.id,
      foodName: foodName ?? this.foodName,
      category: category ?? this.category,
      date: date != null ? DateTime(date.year, date.month, date.day) : this.date,
      time: time ?? this.time,
      description: description ?? this.description,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'foodName': foodName,
      'category': category.storageKey,
      'date': dateKey,
      'time': time,
      'description': description,
      'imagePath': imagePath,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    final rawDate = (map['date'] as String?) ?? '';
    DateTime parsedDate;
    try {
      final d = DateTime.parse(rawDate);
      parsedDate = DateTime(d.year, d.month, d.day);
    } catch (_) {
      final now = DateTime.now();
      parsedDate = DateTime(now.year, now.month, now.day);
    }

    final rawCreatedAt = (map['createdAt'] as String?) ?? '';
    DateTime parsedCreatedAt;
    try {
      parsedCreatedAt = DateTime.parse(rawCreatedAt);
    } catch (_) {
      parsedCreatedAt = DateTime.now();
    }

    return Meal(
      id: (map['id'] as String?) ?? '',
      foodName: (map['foodName'] as String?) ?? 'Untitled Meal',
      category: MealCategoryX.fromStorageKey(map['category'] as String?),
      date: parsedDate,
      time: (map['time'] as String?) ?? '12:00',
      description: (map['description'] as String?) ?? '',
      imagePath: map['imagePath'] as String?,
      notes: map['notes'] as String?,
      createdAt: parsedCreatedAt,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Meal.fromJson(String source) =>
      Meal.fromMap(jsonDecode(source) as Map<String, dynamic>);

  /// Comparator sorting meals chronologically by date, then time, then createdAt.
  static int compareChronological(Meal a, Meal b) {
    final dateCompare = a.dateKey.compareTo(b.dateKey);
    if (dateCompare != 0) return dateCompare;
    final timeCompare = a.minutesSinceMidnight.compareTo(b.minutesSinceMidnight);
    if (timeCompare != 0) return timeCompare;
    return a.createdAt.compareTo(b.createdAt);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Meal &&
        other.id == id &&
        other.foodName == foodName &&
        other.category == category &&
        other.dateKey == dateKey &&
        other.time == time &&
        other.description == description &&
        other.imagePath == imagePath &&
        other.notes == notes;
  }

  @override
  int get hashCode => Object.hash(
        id,
        foodName,
        category,
        dateKey,
        time,
        description,
        imagePath,
        notes,
      );
}

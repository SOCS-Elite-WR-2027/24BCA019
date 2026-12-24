import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Centralized date and time formatting helpers powered by `intl`.
class DateTimeUtils {
  DateTimeUtils._();

  static final DateFormat _dayKeyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _fullDateFormat = DateFormat('EEEE, MMM d, yyyy');
  static final DateFormat _mediumDateFormat = DateFormat('EEE, MMM d');
  static final DateFormat _shortDateFormat = DateFormat('MMM d');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _weekdayFormat = DateFormat('EEEE');
  static final DateFormat _shortWeekdayFormat = DateFormat('EEE');

  /// Normalizes any [DateTime] to local midnight (00:00:00).
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Today at local midnight.
  static DateTime get today => dateOnly(DateTime.now());

  /// Yesterday at local midnight.
  static DateTime get yesterday => today.subtract(const Duration(days: 1));

  /// Stable storage key (e.g., "2026-12-24").
  static String toDateKey(DateTime date) => _dayKeyFormat.format(dateOnly(date));

  /// Parses a "yyyy-MM-dd" key back into a local [DateTime].
  static DateTime fromDateKey(String key) {
    try {
      return dateOnly(DateTime.parse(key));
    } catch (_) {
      return today;
    }
  }

  /// True when [a] and [b] fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatFullDate(DateTime date) => _fullDateFormat.format(date);

  static String formatMediumDate(DateTime date) =>
      _mediumDateFormat.format(date);

  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  static String formatMonthYear(DateTime date) => _monthYearFormat.format(date);

  static String formatWeekday(DateTime date) => _weekdayFormat.format(date);

  static String formatShortWeekday(DateTime date) =>
      _shortWeekdayFormat.format(date);

  /// Friendly label such as "Today", "Yesterday", or "Monday".
  static String formatFriendlyDay(DateTime date) {
    final normalized = dateOnly(date);
    if (isSameDay(normalized, today)) return 'Today';
    if (isSameDay(normalized, yesterday)) return 'Yesterday';
    return _weekdayFormat.format(normalized);
  }

  /// Friendly label with date, e.g., "Today · Dec 24" or "Mon · Dec 21".
  static String formatDayWithShortDate(DateTime date) {
    final normalized = dateOnly(date);
    if (isSameDay(normalized, today)) {
      return 'Today · ${_shortDateFormat.format(normalized)}';
    }
    if (isSameDay(normalized, yesterday)) {
      return 'Yesterday · ${_shortDateFormat.format(normalized)}';
    }
    return '${_shortWeekdayFormat.format(normalized)} · ${_shortDateFormat.format(normalized)}';
  }

  /// Converts a [TimeOfDay] to 24-hour "HH:mm" storage string.
  static String toTimeStorageString(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Formats a 24-hour "HH:mm" string into 12-hour display (e.g., "7:30 AM").
  static String formatTimeString(String time24) {
    final parts = time24.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 12) : 12;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return formatTimeOfDay(
      TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59)),
    );
  }

  /// Formats [TimeOfDay] into 12-hour display (e.g., "12:30 PM").
  static String formatTimeOfDay(TimeOfDay time) {
    final dt = DateTime(2026, 1, 1, time.hour, time.minute);
    return DateFormat('h:mm a').format(dt);
  }

  /// Formats total minutes since midnight into 12-hour display (e.g., "8:15 AM").
  static String formatMinutesSinceMidnight(double? minutes) {
    if (minutes == null || minutes.isNaN) return '—';
    final rounded = minutes.round().clamp(0, 1439);
    final hour = rounded ~/ 60;
    final minute = rounded % 60;
    return formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));
  }

  /// Returns a human-readable duration between two minute-of-day timestamps.
  static String formatGap(int fromMinutes, int toMinutes) {
    final diff = toMinutes - fromMinutes;
    if (diff <= 0) return 'Same time';
    final hours = diff ~/ 60;
    final mins = diff % 60;
    if (hours == 0) return '${mins}m gap';
    if (mins == 0) return '${hours}h gap';
    return '${hours}h ${mins}m gap';
  }

  /// Formats a signed shift in minutes (e.g., "+30m later", "20m earlier").
  static String formatTimingShift(int deltaMinutes) {
    final abs = deltaMinutes.abs();
    if (abs < 15) return 'On routine';
    final hours = abs ~/ 60;
    final mins = abs % 60;
    final span = hours == 0
        ? '${mins}m'
        : mins == 0
            ? '${hours}h'
            : '${hours}h ${mins}m';
    return deltaMinutes > 0 ? '$span later' : '$span earlier';
  }

  /// Generates inclusive list of normalized days from [start] to [end].
  static List<DateTime> daysInRange(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    if (e.isBefore(s)) return <DateTime>[];
    final result = <DateTime>[];
    var current = s;
    while (!current.isAfter(e)) {
      result.add(current);
      current = current.add(const Duration(days: 1));
    }
    return result;
  }

  /// Generates a time-of-day greeting for the Home Dashboard.
  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Good night';
  }
}

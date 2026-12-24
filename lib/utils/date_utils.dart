import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Date/time helpers shared across screens and the database layer.
class DateUtils {
  DateUtils._();

  /// Compact date integer: `yyyy * 10000 + mm * 100 + dd`.
  static int compactDate(DateTime d) =>
      d.year * 10000 + d.month * 100 + d.day;

  static int compactToday() => compactDate(DateTime.now());

  /// Inverse of [compactDate] (local time).
  static DateTime fromCompact(int compact) {
    final yyyy = compact ~/ 10000;
    final mm = (compact % 10000) ~/ 100;
    final dd = compact % 100;
    return DateTime(yyyy, mm, dd);
  }

  static String formatDay(int compact) =>
      DateFormat.yMMMd().format(fromCompact(compact));

  static String formatDateTime(DateTime dt) =>
      DateFormat.yMd().add_Hm().format(dt);

  static String formatTime(DateTime dt) => DateFormat.Hm().format(dt);

  /// "Minutes since midnight" -> "HH:mm".
  static String minutesToTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  /// Relative "due" label (e.g. "in 3 h", "yesterday").
  @visibleForTesting
  static String relativeDue(DateTime dueAt, {DateTime? now}) {
    now ??= DateTime.now();
    final diff = dueAt.difference(now);
    final absSeconds = diff.inSeconds.abs();
    if (absSeconds < 60) return dueAt.isAfter(now) ? 'now' : 'just now';
    if (absSeconds < 3600) {
      final m = (absSeconds / 60).round();
      return dueAt.isAfter(now) ? 'in $m m' : '$m m ago';
    }
    if (absSeconds < 86400) {
      final h = (absSeconds / 3600).round();
      return dueAt.isAfter(now) ? 'in $h h' : '$h h ago';
    }
    final days = (absSeconds / 86400).round();
    return dueAt.isAfter(now) ? 'in $days d' : '$days d ago';
  }

  /// Start of [day] at 00:00:00 local.
  static DateTime startOfDay(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  /// End of [day] at 23:59:59.999 local.
  static DateTime endOfDay(DateTime day) =>
      DateTime(day.year, day.month, day.day, 23, 59, 59, 999);

  /// Returns [true] when [day] matches a routine's schedule (daily, weekly
  /// with `days` as 1..7 Mon..Sun, or monthly on [monthDay]).
  @visibleForTesting
  static bool isScheduledDay({
    required String scheduleType,
    required String daysOfWeek,
    required DateTime day,
  }) {
    switch (scheduleType) {
      case 'daily':
        return true;
      case 'weekly':
        if (daysOfWeek.isEmpty) return false;
        final set = daysOfWeek
            .split(',')
            .where((e) => e.trim().isNotEmpty)
            .map(int.tryParse)
            .whereType<int>()
            .toSet();
        // DateTime weekday: 1 = Monday .. 7 = Sunday.
        return set.contains(day.weekday);
      case 'monthly':
        if (daysOfWeek.isEmpty) return false;
        final m = int.tryParse(daysOfWeek) ?? 0;
        return m > 0 && day.day == m;
      default:
        return false;
    }
  }

  /// Today's day-of-week number 1..7 (Monday..Sunday) for quick pickers.
  static const List<int> weekDays = [1, 2, 3, 4, 5, 6, 7];
}

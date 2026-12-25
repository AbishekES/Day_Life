import 'package:daylife/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('compactDate / fromCompact', () {
    test('encodes a local date as yyyy*10000 + mm*100 + dd', () {
      expect(DateUtils.compactDate(DateTime(2026, 12, 25)), 20261225);
      expect(DateUtils.compactDate(DateTime(2026, 1, 1)), 20260101);
      expect(DateUtils.compactDate(DateTime(2026, 11, 5)), 20261105);
    });

    test('decodes compact dates back to local dates', () {
      final d = DateUtils.fromCompact(20261225);
      expect(d.year, 2026);
      expect(d.month, 12);
      expect(d.day, 25);
      expect(d.hour, 0);
    });

    test('round-trips through both directions', () {
      const dates = [20260101, 20261225, 20280229, 20300115];
      for (final compact in dates) {
        expect(DateUtils.compactDate(DateUtils.fromCompact(compact)), compact);
      }
    });

    test('compactToday matches compactDate(now)', () {
      expect(DateUtils.compactToday(), DateUtils.compactDate(DateTime.now()));
    });
  });

  group('startOfDay / endOfDay', () {
    test('startOfDay strips time-of-day', () {
      final d = DateUtils.startOfDay(DateTime(2026, 12, 25, 15, 30, 45, 999));
      expect(d, DateTime(2026, 12, 25));
    });

    test('endOfDay is 23:59:59.999 local', () {
      final d = DateUtils.endOfDay(DateTime(2026, 12, 25, 3, 0));
      expect(d, DateTime(2026, 12, 25, 23, 59, 59, 999));
    });
  });

  group('minutesToTime', () {
    test('formats minutes since midnight as HH:mm', () {
      expect(DateUtils.minutesToTime(0), '00:00');
      expect(DateUtils.minutesToTime(480), '08:00');
      expect(DateUtils.minutesToTime(750), '12:30');
      expect(DateUtils.minutesToTime(1439), '23:59');
    });
  });

  group('relativeDue', () {
    final now = DateTime(2026, 12, 25, 12, 0);

    test('future dues read "in …"', () {
      expect(DateUtils.relativeDue(now.add(const Duration(hours: 3)), now: now),
          'in 3 h');
      expect(DateUtils.relativeDue(now.add(const Duration(minutes: 30)),
          now: now), 'in 30 m');
      expect(DateUtils.relativeDue(now.add(const Duration(days: 15)),
          now: now), 'in 15 d');
    });

    test('past dues read "… ago"', () {
      expect(DateUtils.relativeDue(now.subtract(const Duration(minutes: 5)),
          now: now), '5 m ago');
      expect(DateUtils.relativeDue(now.subtract(const Duration(hours: 2)),
          now: now), '2 h ago');
    });

    test('within a minute is "now"', () {
      expect(DateUtils.relativeDue(now.add(const Duration(seconds: 30)),
          now: now), 'now');
      expect(DateUtils.relativeDue(now.subtract(const Duration(seconds: 30)),
          now: now), 'just now');
    });
  });

  group('isScheduledDay', () {
    // 2026-12-25 is a Friday (weekday 5).
    final friday = DateTime(2026, 12, 25);

    test('daily matches any day', () {
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'daily', daysOfWeek: '', day: friday),
          isTrue);
    });

    test('weekly matches the listed weekdays only', () {
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'weekly', daysOfWeek: '5', day: friday),
          isTrue);
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'weekly', daysOfWeek: '1,3', day: friday),
          isFalse);
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'weekly', daysOfWeek: '', day: friday),
          isFalse);
    });

    test('monthly matches the listed day-of-month only', () {
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'monthly', daysOfWeek: '25', day: friday),
          isTrue);
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'monthly', daysOfWeek: '24', day: friday),
          isFalse);
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'monthly', daysOfWeek: '', day: friday),
          isFalse);
    });

    test('unknown schedule types never match', () {
      expect(
          DateUtils.isScheduledDay(
              scheduleType: 'yearly', daysOfWeek: '5', day: friday),
          isFalse);
    });
  });

  test('weekDays lists Monday..Sunday as 1..7', () {
    expect(DateUtils.weekDays, [1, 2, 3, 4, 5, 6, 7]);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/utils/weekly_uptime.dart';

void main() {
  group('weeklyUptime', () {
    test('returns seven days, oldest first, ending with today', () {
      final now = DateTime(2026, 12, 23, 12);
      final week = weeklyUptime(now: now, uptime: const Duration(hours: 1));
      expect(week, hasLength(7));
      expect(week.first.day, DateTime(2026, 12, 17));
      expect(week.last.day, DateTime(2026, 12, 23));
    });

    test('a phone up for 3 h at noon fills only the first half of today', () {
      final now = DateTime(2026, 12, 23, 12);
      final week = weeklyUptime(now: now, uptime: const Duration(hours: 3));
      expect(week.last.up, const Duration(hours: 3));
      expect(week.last.fraction, closeTo(3 / 24, 1e-9));
      for (final d in week.take(6)) {
        expect(d.up, Duration.zero);
        expect(d.fraction, 0);
      }
    });

    test('crossing midnight splits the uptime over two days', () {
      final now = DateTime(2026, 12, 23, 2);
      final week = weeklyUptime(now: now, uptime: const Duration(hours: 5));
      expect(week[5].up, const Duration(hours: 3));
      expect(week[6].up, const Duration(hours: 2));
      expect(week[4].up, Duration.zero);
    });

    test('a long uptime fills the whole days between boot and today', () {
      final now = DateTime(2026, 12, 23, 6);
      final week = weeklyUptime(
        now: now,
        uptime: const Duration(days: 3, hours: 6, minutes: 30),
      );
      expect(week[2].up, const Duration(minutes: 30));
      expect(week[3].fraction, 1);
      expect(week[4].fraction, 1);
      expect(week[5].fraction, 1);
      expect(week[6].up, const Duration(hours: 6));
      expect(week[1].up, Duration.zero);
    });

    test('an uptime past the window fills every day', () {
      final now = DateTime(2026, 12, 23, 6);
      final week = weeklyUptime(now: now, uptime: const Duration(days: 40));
      expect(week.take(6).map((d) => d.fraction), everyElement(1));
      expect(week.last.fraction, closeTo(6 / 24, 1e-9));
    });

    test('zero uptime leaves every bar empty', () {
      final week = weeklyUptime(
        now: DateTime(2026, 12, 23, 6),
        uptime: Duration.zero,
      );
      expect(week.map((d) => d.up), everyElement(Duration.zero));
    });

    test('day edges come from the calendar, so a 25 h day still fills', () {
      // 2026-10-25 is not a DST day in every zone, so build the expectation
      // from the calendar: whatever the zone does, a full day is fraction 1.
      final now = DateTime(2026, 10, 26, 0, 0, 1);
      final week = weeklyUptime(now: now, uptime: const Duration(days: 30));
      final day = week[5];
      expect(day.day, DateTime(2026, 10, 25));
      expect(
        day.span,
        DateTime(2026, 10, 26).difference(DateTime(2026, 10, 25)),
      );
      expect(day.up, day.span);
      expect(day.fraction, 1);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';
import 'package:spectra/features/device/domain/entities/reading_sample.dart';
import 'package:spectra/features/device/domain/reading_history.dart';

final _now = DateTime(2026, 12, 9, 12);

ReadingSample _s(Duration ago, double? cpu, {double? gpu}) => ReadingSample(
  at: _now.subtract(ago),
  values: {Reading.cpu: cpu, Reading.gpu: gpu},
);

void main() {
  group('ReadingHistory', () {
    test('merges out-of-order, overlapping lists without duplicates', () {
      final h = ReadingHistory()
        ..addAll([
          _s(const Duration(seconds: 10), 10),
          _s(const Duration(seconds: 20), 20),
        ])
        ..addAll([
          _s(const Duration(seconds: 4), 40),
          _s(const Duration(seconds: 10), 11), // same instant: replaces
          _s(const Duration(seconds: 20), 21),
        ]);
      final s = h.series(Reading.cpu, DashboardPeriod.oneMinute, _now);
      // The samples are the only readings that are not a bridged gap.
      expect(
        s.points
            .whereType<double>()
            .where((v) => v % 1 == 0 && (v == 21 || v == 11 || v == 40))
            .toList(),
        [21, 11, 40],
      );
      expect([s.min, s.max, s.current], [11, 40, 40]);
    });

    test('a background step of 10 s is joined, a longer gap is not', () {
      final h = ReadingHistory()
        ..add(_s(const Duration(seconds: 40), 0))
        ..add(_s(const Duration(seconds: 30), 10))
        ..add(_s(const Duration(seconds: 20), 20))
        ..add(_s(const Duration(seconds: 10), 30))
        ..add(_s(Duration.zero, 40));
      final pts = h.series(Reading.cpu, DashboardPeriod.oneMinute, _now).points;
      final f = pts.indexWhere((p) => p != null);
      expect(pts.sublist(f).every((p) => p != null), isTrue);
      final far = ReadingHistory()
        ..add(_s(const Duration(seconds: 50), 1))
        ..add(_s(Duration.zero, 2));
      final gaps = far.series(Reading.cpu, DashboardPeriod.oneMinute, _now);
      expect(gaps.points.whereType<double>().length, 2);
    });

    test('null values stay gaps and never count in min/max', () {
      final h = ReadingHistory()
        ..add(_s(const Duration(seconds: 20), 30))
        ..add(_s(const Duration(seconds: 10), null))
        ..add(_s(const Duration(seconds: 4), 50));
      final s = h.series(Reading.cpu, DashboardPeriod.oneMinute, _now);
      expect([s.min, s.max, s.current], [30, 50, 50]);
      final none = h.series(Reading.gpu, DashboardPeriod.oneMinute, _now);
      expect(none.points.every((p) => p == null), isTrue);
      expect([none.min, none.max, none.current], [null, null, null]);
      expect(none.collecting, isTrue);
    });

    test('1 h with 3 min of data fills the right end of a full axis', () {
      final h = ReadingHistory();
      for (var sec = 0; sec <= 180; sec += 30) {
        h.add(_s(Duration(seconds: sec), 10 + sec / 30));
      }
      final s = h.series(Reading.cpu, DashboardPeriod.oneHour, _now);
      expect(s.points.length, 120);
      expect(s.points.sublist(0, 113).every((p) => p == null), isTrue);
      expect(s.points.sublist(113).every((p) => p != null), isTrue);
      expect([s.min, s.max, s.current], [10, 16, 10]);
    });

    test('30 min buckets are means per 15 s', () {
      final h = ReadingHistory()
        ..add(_s(const Duration(seconds: 2), 10))
        ..add(_s(const Duration(seconds: 5), 20));
      final s = h.series(Reading.cpu, DashboardPeriod.thirtyMinutes, _now);
      expect(s.points.length, 120);
      expect(s.points[s.points.length - 2], 15);
    });

    test('1 min and 5 min are raw, at most 150 points', () {
      final h = ReadingHistory();
      expect(
        h.series(Reading.cpu, DashboardPeriod.oneMinute, _now).points.length,
        30,
      );
      expect(
        h.series(Reading.cpu, DashboardPeriod.fiveMinutes, _now).points.length,
        150,
      );
    });

    test('drops samples older than 70 min', () {
      final h = ReadingHistory()
        ..add(_s(const Duration(minutes: 75), 99))
        ..add(_s(Duration.zero, 1));
      final s = h.series(Reading.cpu, DashboardPeriod.oneHour, _now);
      expect(s.points.whereType<double>().toList(), [1]);
      h.add(_s(const Duration(minutes: 80), 98));
      expect(h.series(Reading.cpu, DashboardPeriod.oneHour, _now).max, 1);
    });

    test('a live null does not erase a stored value', () {
      final h = ReadingHistory()
        ..add(
          ReadingSample(
            at: _now.subtract(const Duration(seconds: 10)),
            values: const {Reading.batteryTemp: 30},
          ),
        )
        ..add(
          ReadingSample(
            at: _now.subtract(const Duration(milliseconds: 9500)),
            values: const {Reading.batteryTemp: null},
          ),
        );
      final s = h.series(Reading.batteryTemp, DashboardPeriod.oneMinute, _now);
      expect(s.current, 30);
    });

    test('jittered 2 s samples leave no gaps in 1 min', () {
      final h = ReadingHistory();
      var ms = 0;
      for (var i = 0; ms < 60000; i++) {
        h.add(_s(Duration(milliseconds: 60000 - ms), 1.0 + i));
        ms += i.isEven ? 1900 : 2100;
      }
      final pts = h.series(Reading.cpu, DashboardPeriod.oneMinute, _now).points;
      final f = pts.indexWhere((p) => p != null);
      final l = pts.lastIndexWhere((p) => p != null);
      expect(pts.sublist(f, l + 1).every((p) => p != null), isTrue);
    });

    test('collecting is true with 0 or 1 point', () {
      final h = ReadingHistory();
      expect(
        h.series(Reading.cpu, DashboardPeriod.oneMinute, _now).collecting,
        isTrue,
      );
      h.add(_s(const Duration(seconds: 3), 5));
      expect(
        h.series(Reading.cpu, DashboardPeriod.oneMinute, _now).collecting,
        isTrue,
      );
      h.add(_s(const Duration(seconds: 9), 6));
      expect(
        h.series(Reading.cpu, DashboardPeriod.oneMinute, _now).collecting,
        isFalse,
      );
    });
  });
}

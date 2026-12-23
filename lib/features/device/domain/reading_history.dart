import 'package:equatable/equatable.dart';

import 'entities/dashboard_period.dart';
import 'entities/reading_sample.dart';

/// One reading over a period: `points` run oldest to newest across the whole
/// span, `null` is a gap.
final class ReadingSeries extends Equatable {
  const ReadingSeries({required this.points, this.current, this.min, this.max});

  final List<double?> points;
  final double? current;
  final double? min;
  final double? max;

  /// Too little data to draw a line yet.
  bool get collecting => points.whereType<double>().length < 2;

  @override
  List<Object?> get props => [points, current, min, max];
}

/// Recent samples, merged from storage and live readings: sorted by time,
/// deduplicated, trimmed, and downsampled per period.
class ReadingHistory {
  ReadingHistory({this.keep = const Duration(minutes: 70)});

  static const Duration _sameInstant = Duration(seconds: 1);
  static const Duration _rawSlot = Duration(seconds: 2);

  final Duration keep;
  List<ReadingSample> _samples = const [];

  void add(ReadingSample sample) => addAll([sample]);

  void addAll(Iterable<ReadingSample> samples) {
    final indexed = [..._samples, ...samples].indexed.toList()
      ..sort((a, b) {
        final byTime = a.$2.at.compareTo(b.$2.at);
        return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
      });
    final merged = <ReadingSample>[];
    for (final (_, s) in indexed) {
      if (merged.isNotEmpty &&
          s.at.difference(merged.last.at) <= _sameInstant) {
        merged[merged.length - 1] = _merge(merged.last, s);
      } else {
        merged.add(s);
      }
    }
    if (merged.isNotEmpty) {
      final cutoff = merged.last.at.subtract(keep);
      merged.removeWhere((s) => s.at.isBefore(cutoff));
    }
    _samples = merged;
  }

  /// The later sample wins per reading, but a missing value never erases one
  /// the other sample has.
  ReadingSample _merge(ReadingSample earlier, ReadingSample later) {
    final values = {...earlier.values};
    later.values.forEach((k, v) {
      if (v != null || values[k] == null) values[k] = v;
    });
    return ReadingSample(at: later.at, values: values);
  }

  ReadingSeries series(Reading r, DashboardPeriod p, DateTime now) {
    final slotUs = (p.bucket ?? _rawSlot).inMicroseconds;
    final count = p.span.inMicroseconds ~/ slotUs;
    // Slots sit on a fixed grid, so a sample's slot does not move with `now`.
    final newest = now.microsecondsSinceEpoch ~/ slotUs;
    final first = newest - count + 1;
    final sums = List<double>.filled(count, 0);
    final counts = List<int>.filled(count, 0);
    double? current;
    double? min;
    double? max;
    for (final s in _samples) {
      final v = s.values[r];
      if (v == null || s.at.isAfter(now)) continue;
      final slot = s.at.microsecondsSinceEpoch ~/ slotUs;
      if (slot < first) continue;
      final i = slot - first;
      if (p.bucket == null) {
        sums[i] = v; // raw: the latest sample fills the slot
        counts[i] = 1;
      } else {
        sums[i] += v;
        counts[i]++;
      }
      current = v;
      min = min == null || v < min ? v : min;
      max = max == null || v > max ? v : max;
    }
    final points = <double?>[
      for (var i = 0; i < count; i++)
        counts[i] == 0 ? null : sums[i] / counts[i],
    ];
    if (p.bucket == null) _bridgeShortGaps(points);
    return ReadingSeries(points: points, current: current, min: min, max: max);
  }

  /// The most slots a gap can span and still be joined: timing jitter and the
  /// background recorder's 10 s step are not real gaps.
  static const int _maxBridge = 5;

  /// Joins the gaps of at most [_maxBridge] slots between two readings with a
  /// straight line.
  static void _bridgeShortGaps(List<double?> points) {
    var i = 1;
    while (i < points.length - 1) {
      final before = points[i - 1];
      if (points[i] != null || before == null) {
        i++;
        continue;
      }
      var end = i;
      while (end < points.length && points[end] == null) {
        end++;
      }
      final after = end < points.length ? points[end] : null;
      if (after != null && end - i <= _maxBridge) {
        for (var k = i; k < end; k++) {
          points[k] = before + (after - before) * (k - i + 1) / (end - i + 1);
        }
      }
      i = end;
    }
  }
}

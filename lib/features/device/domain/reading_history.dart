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
    final all = [..._samples, ...samples]..sort((a, b) => a.at.compareTo(b.at));
    final merged = <ReadingSample>[];
    for (final s in all) {
      if (merged.isNotEmpty &&
          s.at.difference(merged.last.at) <= _sameInstant) {
        merged[merged.length - 1] = s; // the later one wins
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

  ReadingSeries series(Reading r, DashboardPeriod p, DateTime now) {
    final slot = p.bucket ?? _rawSlot;
    final count = p.span.inMicroseconds ~/ slot.inMicroseconds;
    final start = now.subtract(p.span);
    final sums = List<double>.filled(count, 0);
    final counts = List<int>.filled(count, 0);
    for (final s in _samples) {
      final v = s.values[r];
      if (v == null || s.at.isBefore(start) || s.at.isAfter(now)) continue;
      final i = (s.at.difference(start).inMicroseconds ~/ slot.inMicroseconds)
          .clamp(0, count - 1);
      if (p.bucket == null) {
        sums[i] = v; // raw: the latest sample fills the slot
        counts[i] = 1;
      } else {
        sums[i] += v;
        counts[i]++;
      }
    }
    final points = <double?>[
      for (var i = 0; i < count; i++)
        counts[i] == 0 ? null : sums[i] / counts[i],
    ];
    final data = points.whereType<double>();
    if (data.isEmpty) return ReadingSeries(points: points);
    return ReadingSeries(
      points: points,
      current: data.last,
      min: data.reduce((a, b) => a < b ? a : b),
      max: data.reduce((a, b) => a > b ? a : b),
    );
  }
}

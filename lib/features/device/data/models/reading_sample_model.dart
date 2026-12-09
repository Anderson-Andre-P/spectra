import '../../domain/entities/reading_sample.dart';
import 'map_reader.dart';

/// The widest epoch a [DateTime] can hold, in milliseconds.
const _maxEpochMillis = 8640000000000000;

/// Builds one stored point of the native `history` list; a point without a
/// valid `at` is dropped (null), a reading of the wrong type is a gap.
ReadingSample? readingSampleFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  final at = m.integer('at');
  if (at == null || at.abs() > _maxEpochMillis) return null;
  return ReadingSample(
    at: DateTime.fromMillisecondsSinceEpoch(at),
    values: {for (final r in Reading.values) r: m.decimal(r.name)},
  );
}

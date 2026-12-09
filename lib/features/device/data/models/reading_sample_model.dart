import '../../domain/entities/reading_sample.dart';
import 'map_reader.dart';

/// Builds one stored point of the native `history` list; a point without a
/// valid `at` is dropped (null), a reading of the wrong type is a gap.
ReadingSample? readingSampleFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  final at = m.integer('at');
  if (at == null) return null;
  return ReadingSample(
    at: DateTime.fromMillisecondsSinceEpoch(at),
    values: {for (final r in Reading.values) r: m.decimal(r.name)},
  );
}

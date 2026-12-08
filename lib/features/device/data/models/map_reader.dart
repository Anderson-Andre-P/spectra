import 'dart:typed_data';

/// Typed, null-tolerant reads over a map from the native side. A wrong type
/// is treated as a missing value, never as an error: the platform may send
/// an int where a double was expected.
extension type const MapReader(Map<String, Object?> _m) {
  String? str(String key) => _m[key] is String ? _m[key]! as String : null;

  int? integer(String key) => switch (_m[key]) {
    final num n => n.toInt(),
    _ => null,
  };

  double? decimal(String key) => switch (_m[key]) {
    final num n => n.toDouble(),
    _ => null,
  };

  bool? boolean(String key) => _m[key] is bool ? _m[key]! as bool : null;

  Uint8List? bytes(String key) =>
      _m[key] is Uint8List ? _m[key]! as Uint8List : null;

  List<String> strings(String key) => switch (_m[key]) {
    final List<Object?> l => [for (final e in l) ?(e is String ? e : null)],
    _ => const [],
  };

  List<double> doubles(String key) => switch (_m[key]) {
    final List<Object?> l => [
      for (final e in l) ?(e is num ? e.toDouble() : null),
    ],
    _ => const [],
  };

  /// The nested map at [key], or an empty reader.
  MapReader map(String key) => switch (_m[key]) {
    final Map<Object?, Object?> m => MapReader(Map<String, Object?>.from(m)),
    _ => const MapReader({}),
  };

  /// The nested maps of the list at [key].
  List<MapReader> maps(String key) => switch (_m[key]) {
    final List<Object?> l => [
      for (final e in l)
        if (e is Map<Object?, Object?>) MapReader(Map<String, Object?>.from(e)),
    ],
    _ => const [],
  };
}

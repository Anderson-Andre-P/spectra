import '../../domain/entities/action_outcomes.dart';
import '../../domain/entities/motion_readings.dart';
import '../../domain/entities/signal_readings.dart';

double? _double(Object? v) => v is num ? v.toDouble() : null;

int? _int(Object? v) => v is num ? v.round() : null;

bool? _bool(Object? v) => v is bool ? v : null;

String? _string(Object? v) => v is String && v.isNotEmpty ? v : null;

/// A network from the native `wifiScan` list.
WifiNetwork wifiNetworkFromMap(Map<String, Object?> m) => WifiNetwork(
  ssid: _string(m['ssid']),
  rssiDbm: _int(m['rssi']),
  frequencyMhz: _int(m['frequencyMhz']),
  secured: _bool(m['secured']),
  connected: m['connected'] == true,
);

/// A reading from the native `gps` stream.
GpsReading gpsReadingFromMap(Map<String, Object?> m) => GpsReading(
  latitude: _double(m['latitude']),
  longitude: _double(m['longitude']),
  accuracyM: _double(m['accuracyM']),
  satellitesVisible: _int(m['satellitesVisible']),
  satellitesUsed: _int(m['satellitesUsed']),
);

/// A SIM from the native `sim` stream. A slot that is missing reads as 0.
SimSignal simSignalFromMap(Map<String, Object?> m) => SimSignal(
  slot: _int(m['slot']) ?? 0,
  carrier: _string(m['carrier']),
  technology: _string(m['technology']),
  dbm: _int(m['dbm']),
  roaming: _bool(m['roaming']),
  esim: _bool(m['esim']),
);

/// A three-axis sensor value (`[x, y, z]`); `null` unless it has three
/// numbers.
Vector3? vector3From(Object? v) {
  if (v is! List || v.length < 3) return null;
  final x = _double(v[0]);
  final y = _double(v[1]);
  final z = _double(v[2]);
  if (x == null || y == null || z == null) return null;
  return (x: x, y: y, z: z);
}

/// The outcome the native camera call answers; unknown reads as unavailable.
CameraOutcome cameraOutcomeFrom(String code) =>
    CameraOutcome.values.asNameMap()[code] ?? CameraOutcome.unavailable;

/// The native name of [effect].
String hapticName(HapticEffect effect) => switch (effect) {
  HapticEffect.doubleTick => 'double',
  _ => effect.name,
};

/// A power event from the native `power` stream; unknown reads as `null`.
PowerButtonEvent? powerEventFrom(String code) =>
    PowerButtonEvent.values.asNameMap()[code];

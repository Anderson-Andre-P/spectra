import 'package:permission_handler/permission_handler.dart' as ph;

import '../../../core/platform/signal_test_channel.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/entities/test_access.dart';
import '../domain/repositories/test_signals_repository.dart';
import 'models/signal_models.dart';

/// Thin wrapper over `permission_handler`, so the repository can be tested
/// without the plugin.
class TestPermissionGateway {
  const TestPermissionGateway();

  ph.Permission _of(TestPermission p) => switch (p) {
    TestPermission.location => ph.Permission.locationWhenInUse,
    TestPermission.phone => ph.Permission.phone,
    TestPermission.microphone => ph.Permission.microphone,
    TestPermission.nearbyDevices => ph.Permission.bluetoothScan,
  };

  Future<ph.PermissionStatus> status(TestPermission p) => _of(p).status;

  Future<ph.PermissionStatus> request(TestPermission p) => _of(p).request();

  Future<void> openAppSettings() => ph.openAppSettings();
}

/// Maps the signal channels and the permission plugin onto the radio port.
final class TestSignalsRepositoryImpl implements TestSignalsRepository {
  TestSignalsRepositoryImpl(this._channel, this._gateway);

  final SignalTestChannel _channel;
  final TestPermissionGateway _gateway;

  static TestAccess _access(ph.PermissionStatus s) => switch (s) {
    ph.PermissionStatus.granted ||
    ph.PermissionStatus.limited => TestAccess.granted,
    ph.PermissionStatus.permanentlyDenied ||
    ph.PermissionStatus.restricted => TestAccess.blocked,
    ph.PermissionStatus.denied ||
    ph.PermissionStatus.provisional => TestAccess.denied,
  };

  /// Before Android 12 a Bluetooth scan is a location permission; the
  /// plugin reads `BLUETOOTH_SCAN` as granted there.
  Future<TestPermission> _effective(TestPermission permission) async =>
      permission == TestPermission.nearbyDevices &&
          await _channel.bluetoothNeedsLocation()
      ? TestPermission.location
      : permission;

  @override
  Future<TestAccess> access(TestPermission permission) async =>
      _access(await _gateway.status(await _effective(permission)));

  @override
  Future<TestAccess> request(TestPermission permission) async =>
      _access(await _gateway.request(await _effective(permission)));

  @override
  Future<void> openAppSettings() => _gateway.openAppSettings();

  @override
  Future<List<WifiNetwork>> scanWifi() async => [
    for (final m in await _channel.wifiScan()) wifiNetworkFromMap(m),
  ];

  @override
  Stream<GpsReading> gps() => _channel.gps().map(gpsReadingFromMap);

  @override
  Stream<List<NearbyBluetoothDevice>> bluetoothScan() => _channel
      .bluetooth()
      .map((list) => [for (final m in list) nearbyBluetoothFromMap(m)]);

  @override
  Stream<List<SimSignal>> simSignals() =>
      _channel.sim().map((sims) => [for (final m in sims) simSignalFromMap(m)]);
}

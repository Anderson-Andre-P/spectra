import '../entities/signal_readings.dart';
import '../entities/test_access.dart';

/// The radios the tests read: Wi-Fi, GPS and the SIMs. Implementations throw
/// `AppException`s; usecases turn them into failures.
abstract interface class TestSignalsRepository {
  Future<TestAccess> access(TestPermission permission);

  /// Asks the system for [permission] and returns where it stands.
  Future<TestAccess> request(TestPermission permission);

  Future<void> openAppSettings();

  /// A fresh scan (the cached results if the system throttles scanning),
  /// strongest first.
  Future<List<WifiNetwork>> scanWifi();

  /// Position and satellites while listened; closes when cancelled.
  Stream<GpsReading> gps();

  /// The Bluetooth devices around, strongest first: a list on each change
  /// while a scan runs, closing when the scan ends or is cancelled.
  Stream<List<NearbyBluetoothDevice>> bluetoothScan();

  /// Every SIM slot with a SIM, now and on each change.
  Stream<List<SimSignal>> simSignals();
}

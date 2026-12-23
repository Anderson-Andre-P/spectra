import 'dart:async';

import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device_tests/application/signal_access.dart';
import 'package:spectra/features/device_tests/domain/entities/action_outcomes.dart';
import 'package:spectra/features/device_tests/domain/entities/motion_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_actions_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_motion_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_signals_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/test_access_usecases.dart';

/// A controllable radio port: set the fields, push into the controllers.
class FakeSignals implements TestSignalsRepository {
  TestAccess current = TestAccess.granted;
  TestAccess afterRequest = TestAccess.granted;
  Object? accessError;
  var settingsOpened = 0;
  var scans = 0;
  Object? scanError;
  List<WifiNetwork> networks = const [];
  final gpsController = StreamController<GpsReading>();
  final simController = StreamController<List<SimSignal>>();
  final bluetoothController =
      StreamController<List<NearbyBluetoothDevice>>.broadcast();
  var bluetoothScans = 0;

  @override
  Future<TestAccess> access(TestPermission permission) async =>
      accessError == null ? current : throw accessError!;

  @override
  Future<TestAccess> request(TestPermission permission) async {
    current = afterRequest;
    return afterRequest;
  }

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  @override
  Future<List<WifiNetwork>> scanWifi() async {
    scans++;
    return scanError == null ? networks : throw scanError!;
  }

  @override
  Stream<GpsReading> gps() => gpsController.stream;

  @override
  Stream<List<SimSignal>> simSignals() => simController.stream;

  @override
  Stream<List<NearbyBluetoothDevice>> bluetoothScan() {
    bluetoothScans++;
    return bluetoothController.stream;
  }
}

SignalAccessGate gateOf(FakeSignals r, TestPermission p) => SignalAccessGate(
  p,
  CheckTestAccess(r),
  RequestTestAccess(r),
  OpenTestSettings(r),
);

class FakeMotion implements TestMotionRepository {
  final compassController = StreamController<CompassReading>();
  final gyroController = StreamController<GyroReading>();
  final orientationController = StreamController<ScreenOrientation>();
  final powerController = StreamController<ScreenPowerEvent>();

  @override
  Stream<CompassReading> compass() => compassController.stream;
  @override
  Stream<GyroReading> gyroscope() => gyroController.stream;
  @override
  Stream<ScreenOrientation> orientation() => orientationController.stream;
  @override
  Stream<ScreenPowerEvent> powerButton() => powerController.stream;
}

class FakeActions implements TestActionsRepository {
  CameraOutcome outcome = CameraOutcome.ok;
  Object? error;
  final facings = <CameraFacing>[];
  final effects = <HapticEffect>[];
  Completer<void>? hold;

  @override
  Future<CameraOutcome> captureImage(CameraFacing facing) async {
    facings.add(facing);
    await hold?.future;
    return error == null ? outcome : throw error!;
  }

  @override
  Future<void> playHaptic(HapticEffect effect) async {
    effects.add(effect);
    await hold?.future;
    if (error != null) throw error!;
  }
}

const unavailable = UnavailableException('no native side');

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device_tests/domain/entities/action_outcomes.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_actions_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_signals_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/scan_wifi.dart';
import 'package:spectra/features/device_tests/domain/usecases/test_access_usecases.dart';
import 'package:spectra/features/device_tests/domain/usecases/test_actions_usecases.dart';

class _Signals implements TestSignalsRepository {
  Object? error;

  @override
  Future<TestAccess> access(TestPermission permission) async =>
      error == null ? TestAccess.denied : throw error!;

  @override
  Future<TestAccess> request(TestPermission permission) async =>
      error == null ? TestAccess.granted : throw error!;

  @override
  Future<void> openAppSettings() async {
    if (error != null) throw error!;
  }

  @override
  Future<List<WifiNetwork>> scanWifi() async =>
      error == null ? const [WifiNetwork(ssid: 'a')] : throw error!;

  @override
  Stream<GpsReading> gps() => const Stream.empty();

  @override
  Stream<List<SimSignal>> simSignals() => const Stream.empty();

  @override
  Stream<List<NearbyBluetoothDevice>> bluetoothScan() => const Stream.empty();
}

class _Actions implements TestActionsRepository {
  Object? error;

  @override
  Future<CameraOutcome> captureImage(CameraFacing facing) async =>
      error == null ? CameraOutcome.ok : throw error!;

  @override
  Future<void> playHaptic(HapticEffect effect) async {
    if (error != null) throw error!;
  }
}

void main() {
  const unavailable = UnavailableException('no native side');

  group('access usecases', () {
    test('return the access', () async {
      final r = _Signals();
      expect(
        await CheckTestAccess(r)(TestPermission.location),
        const Success(TestAccess.denied),
      );
      expect(
        await RequestTestAccess(r)(TestPermission.phone),
        const Success(TestAccess.granted),
      );
      expect(await OpenTestSettings(r)(const NoParams()), isA<Success<void>>());
    });

    test('never throw', () async {
      final r = _Signals()..error = unavailable;
      expect(
        await CheckTestAccess(r)(TestPermission.location),
        isA<ResultFailure<TestAccess>>(),
      );
      expect(
        await RequestTestAccess(r)(TestPermission.location),
        isA<ResultFailure<TestAccess>>(),
      );
      expect(
        await OpenTestSettings(r)(const NoParams()),
        isA<ResultFailure<void>>(),
      );
    });
  });

  test('ScanWifi returns the networks and maps errors', () async {
    final r = _Signals();
    expect(
      await ScanWifi(r)(const NoParams()),
      const Success([WifiNetwork(ssid: 'a')]),
    );
    r.error = unavailable;
    final failed = await ScanWifi(r)(const NoParams());
    expect(
      (failed as ResultFailure<List<WifiNetwork>>).failure,
      isA<UnavailableFailure>(),
    );
    r.error = StateError('boom');
    expect(
      (await ScanWifi(r)(const NoParams()) as ResultFailure).failure,
      isA<UnexpectedFailure>(),
    );
  });

  test('CaptureCamera and PlayHaptic return Result', () async {
    final r = _Actions();
    expect(
      await CaptureCamera(r)(CameraFacing.rear),
      const Success(CameraOutcome.ok),
    );
    expect(await PlayHaptic(r)(HapticEffect.tick), isA<Success<void>>());
    r.error = unavailable;
    expect(
      await CaptureCamera(r)(CameraFacing.front),
      isA<ResultFailure<CameraOutcome>>(),
    );
    expect(
      await PlayHaptic(r)(HapticEffect.strong),
      isA<ResultFailure<void>>(),
    );
  });
}

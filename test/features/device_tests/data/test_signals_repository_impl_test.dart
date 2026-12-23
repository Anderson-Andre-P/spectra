import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/core/platform/signal_test_channel.dart';
import 'package:spectra/features/device_tests/data/test_actions_repository_impl.dart';
import 'package:spectra/features/device_tests/data/test_motion_repository_impl.dart';
import 'package:spectra/features/device_tests/data/test_signals_repository_impl.dart';
import 'package:spectra/features/device_tests/domain/entities/action_outcomes.dart';
import 'package:spectra/features/device_tests/domain/entities/motion_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';

class _Channel implements SignalTestChannel {
  final calls = <String>[];
  List<Map<String, Object?>> wifi = const [];
  String outcome = 'ok';
  Stream<Map<String, Object?>> gpsStream = const Stream.empty();
  Stream<List<Map<String, Object?>>> simStream = const Stream.empty();
  Stream<String> powerStream = const Stream.empty();
  Stream<List<Map<String, Object?>>> bluetoothStream = const Stream.empty();
  var needsLocation = false;

  @override
  Future<List<Map<String, Object?>>> wifiScan() async => wifi;
  @override
  Future<String> captureImage({required bool front}) async {
    calls.add('capture:${front ? 'front' : 'rear'}');
    return outcome;
  }

  @override
  Future<void> haptic(String effect) async => calls.add('haptic:$effect');
  @override
  Stream<Map<String, Object?>> gps() => gpsStream;
  @override
  Stream<List<Map<String, Object?>>> sim() => simStream;
  @override
  Stream<List<Map<String, Object?>>> bluetooth() => bluetoothStream;
  @override
  Future<bool> bluetoothNeedsLocation() async => needsLocation;
  @override
  Stream<String> power() => powerStream;
}

class _Gateway implements TestPermissionGateway {
  ph.PermissionStatus status_ = ph.PermissionStatus.denied;
  ph.PermissionStatus requested = ph.PermissionStatus.granted;
  var opened = false;
  final asked = <TestPermission>[];

  @override
  Future<ph.PermissionStatus> status(TestPermission p) async {
    asked.add(p);
    return status_;
  }

  @override
  Future<ph.PermissionStatus> request(TestPermission p) async {
    asked.add(p);
    return requested;
  }

  @override
  Future<void> openAppSettings() async => opened = true;
}

class _Device implements DeviceChannel {
  Stream<Map<String, Object?>> events = const Stream.empty();

  @override
  Stream<Map<String, Object?>> sensors() => events;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Channel channel;
  late _Gateway gateway;

  setUp(() {
    channel = _Channel();
    gateway = _Gateway();
  });

  group('TestSignalsRepositoryImpl', () {
    late TestSignalsRepositoryImpl repo;
    setUp(() => repo = TestSignalsRepositoryImpl(channel, gateway));

    test('maps the permission status', () async {
      for (final (status, access) in [
        (ph.PermissionStatus.granted, TestAccess.granted),
        (ph.PermissionStatus.limited, TestAccess.granted),
        (ph.PermissionStatus.denied, TestAccess.denied),
        (ph.PermissionStatus.permanentlyDenied, TestAccess.blocked),
        (ph.PermissionStatus.restricted, TestAccess.blocked),
      ]) {
        gateway.status_ = status;
        expect(await repo.access(TestPermission.location), access);
      }
      expect(await repo.request(TestPermission.phone), TestAccess.granted);
      await repo.openAppSettings();
      expect(gateway.opened, isTrue);
    });

    test('maps the scan, keeping unknown fields null', () async {
      channel.wifi = [
        {
          'ssid': 'home',
          'rssi': -48,
          'frequencyMhz': 5180,
          'secured': true,
          'connected': true,
        },
        {'ssid': '', 'rssi': -80.0},
      ];
      expect(await repo.scanWifi(), const [
        WifiNetwork(
          ssid: 'home',
          rssiDbm: -48,
          frequencyMhz: 5180,
          secured: true,
          connected: true,
        ),
        WifiNetwork(rssiDbm: -80),
      ]);
    });

    test('maps the gps and sim streams', () async {
      channel.gpsStream = Stream.value({
        'latitude': -23.5,
        'longitude': -46.6,
        'accuracyM': 4.5,
        'satellitesVisible': 20,
        'satellitesUsed': 11,
        'satellites': [
          {'azimuth': 90, 'elevation': 30.5, 'used': true},
          {'azimuth': 'x', 'elevation': 10},
        ],
      });
      channel.simStream = Stream.value([
        {
          'slot': 1,
          'carrier': 'Vivo',
          'technology': '5G',
          'dbm': -95,
          'roaming': false,
          'esim': true,
        },
        {'slot': 'x'},
      ]);
      expect(
        await repo.gps().single,
        const GpsReading(
          latitude: -23.5,
          longitude: -46.6,
          accuracyM: 4.5,
          satellitesVisible: 20,
          satellitesUsed: 11,
          satellites: [
            GpsSatellite(azimuthDeg: 90, elevationDeg: 30.5, used: true),
          ],
        ),
      );
      expect(await repo.simSignals().single, const [
        SimSignal(
          slot: 1,
          carrier: 'Vivo',
          technology: '5G',
          dbm: -95,
          roaming: false,
          esim: true,
        ),
        SimSignal(slot: 0),
      ]);
    });
  });

  group('Bluetooth scan', () {
    late TestSignalsRepositoryImpl repo;
    setUp(() => repo = TestSignalsRepositoryImpl(channel, gateway));

    test('maps the devices and masks the address', () async {
      channel.bluetoothStream = Stream.value([
        {
          'name': 'Buds',
          'address': 'AA:BB:CC:DD:EE:FF',
          'rssi': -46,
          'kind': 'audio',
        },
        {'address': 'oops', 'kind': 'toaster'},
      ]);
      expect(await repo.bluetoothScan().single, const [
        NearbyBluetoothDevice(
          name: 'Buds',
          address: '••:••:••:DD:EE:FF',
          rssiDbm: -46,
          kind: BluetoothKind.audio,
        ),
        NearbyBluetoothDevice(address: '••:••:••:••:••:••'),
      ]);
    });

    test('asks BLUETOOTH_SCAN, or the location before Android 12', () async {
      await repo.access(TestPermission.nearbyDevices);
      channel.needsLocation = true;
      await repo.request(TestPermission.nearbyDevices);
      expect(gateway.asked, [
        TestPermission.nearbyDevices,
        TestPermission.location,
      ]);
    });
  });

  group('TestActionsRepositoryImpl', () {
    test('maps the camera outcome and the facing', () async {
      final repo = TestActionsRepositoryImpl(channel);
      expect(await repo.captureImage(CameraFacing.front), CameraOutcome.ok);
      channel.outcome = 'cancelled';
      expect(
        await repo.captureImage(CameraFacing.rear),
        CameraOutcome.cancelled,
      );
      channel.outcome = 'weird';
      expect(
        await repo.captureImage(CameraFacing.rear),
        CameraOutcome.unavailable,
      );
      expect(channel.calls, ['capture:front', 'capture:rear', 'capture:rear']);
    });

    test('sends the native name of each effect', () async {
      final repo = TestActionsRepositoryImpl(channel);
      for (final e in HapticEffect.values) {
        await repo.playHaptic(e);
      }
      expect(channel.calls, [
        'haptic:tick',
        'haptic:light',
        'haptic:medium',
        'haptic:strong',
        'haptic:double',
      ]);
    });
  });

  group('TestMotionRepositoryImpl', () {
    late _Device device;
    late TestMotionRepositoryImpl repo;
    setUp(() {
      device = _Device();
      repo = TestMotionRepositoryImpl(device, channel);
    });

    const flat = [0.0, 0.0, 9.8];

    test('the compass comes from the field and gravity', () async {
      device.events = Stream.value({
        'magnetometer': [0.0, 25.0, -40.0],
        'gravity': flat,
      });
      final r = await repo.compass().first;
      expect(r.headingDeg, closeTo(0, 0.01));
      expect(r.accuracy, CompassAccuracy.high);
    });

    test('the compass falls back to the accelerometer', () async {
      device.events = Stream.value({
        'magnetometer': [-25.0, 0.0, -40.0],
        'accelerometer': flat,
      });
      expect((await repo.compass().first).headingDeg, closeTo(90, 0.01));
    });

    test('the gyroscope reads the rates', () async {
      device.events = Stream.value({
        'gyroscope': [1.0, 2.0, 2.0],
      });
      expect(await repo.gyroscope().first, const GyroReading(x: 1, y: 2, z: 2));
    });

    test('the orientation changes only when it changes', () async {
      device.events = Stream.fromIterable([
        {
          'gravity': [0.0, 9.8, 0.0],
        },
        {
          'gravity': [0.0, 9.7, 0.5],
        },
        {
          'gravity': [9.8, 0.0, 0.0],
        },
      ]);
      expect(await repo.orientation().toList(), [
        ScreenOrientation.portrait,
        ScreenOrientation.landscapeLeft,
      ]);
    });

    test('a phone without the sensor errors as unavailable', () async {
      device.events = Stream.fromIterable([
        for (var i = 0; i < 3; i++) {'accelerometer': flat},
      ]);
      await expectLater(
        repo.gyroscope(),
        emitsError(isA<UnavailableException>()),
      );
    });

    test('the power button maps the screen events', () async {
      channel.powerStream = Stream.fromIterable(['screenOff', 'x', 'screenOn']);
      expect(await repo.powerButton().toList(), [
        ScreenPowerEvent.screenOff,
        ScreenPowerEvent.screenOn,
      ]);
    });
  });
}

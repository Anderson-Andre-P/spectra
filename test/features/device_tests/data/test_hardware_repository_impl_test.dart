import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/core/platform/hardware_test_channel.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device_tests/data/test_hardware_repository_impl.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/usecases/authenticate_fingerprint.dart';
import 'package:spectra/features/device_tests/domain/usecases/play_recording.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_bluetooth.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_charging.dart';
import 'package:spectra/features/device_tests/domain/usecases/run_output.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_sensors.dart';

class _Hardware implements HardwareTestChannel {
  final calls = <String>[];
  String code = 'success';
  bool fail = false;
  Stream<Map<String, Object?>> recording = const Stream.empty();
  Stream<String> keys = const Stream.empty();
  Stream<bool> phones = const Stream.empty();

  Future<void> _c(String s) async {
    calls.add(s);
    if (fail) throw const UnavailableException('no native side');
  }

  @override
  Future<void> setTorch(bool on) => _c('torch:$on');
  @override
  Future<void> playTone({required bool earpiece}) =>
      _c('tone:${earpiece ? 'earpiece' : 'speaker'}');
  @override
  Future<void> stopTone() => _c('stopTone');
  @override
  Future<void> vibrate() => _c('vibrate');
  @override
  Future<void> openBluetoothSettings() => _c('btSettings');
  @override
  Future<void> playRecording() => _c('play');
  @override
  Future<void> discardRecording() => _c('discard');
  @override
  Future<String> authenticate({
    required String title,
    required String subtitle,
    required String cancel,
  }) async {
    await _c('auth:$title|$subtitle|$cancel');
    return code;
  }

  @override
  Stream<Map<String, Object?>> record() => recording;
  @override
  Stream<String> volumeKeys() => keys;
  @override
  Stream<bool> headphones() => phones;
}

class _Device implements DeviceChannel {
  final sections = <String, Map<String, Object?>>{};
  Stream<Map<String, Object?>> events = const Stream.empty();

  @override
  Future<Map<String, Object?>> read(String section) async {
    final m = sections[section];
    if (m == null) throw const UnavailableException('no native side');
    return m;
  }

  @override
  Stream<Map<String, Object?>> sensors() => events;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Hardware hw;
  late _Device dev;
  late TestHardwareRepositoryImpl repo;

  setUp(() {
    hw = _Hardware();
    dev = _Device();
    repo = TestHardwareRepositoryImpl(hw, dev);
  });

  test('each output command reaches its channel call', () async {
    for (final c in const <OutputCommand>[
      TorchSet(true),
      TorchSet(false),
      ToneStarted(ToneOutput.speaker),
      ToneStarted(ToneOutput.earpiece),
      ToneStopped(),
      VibrationStarted(),
      BluetoothSettingsOpened(),
    ]) {
      await repo.run(c);
    }
    expect(hw.calls, [
      'torch:true',
      'torch:false',
      'tone:speaker',
      'tone:earpiece',
      'stopTone',
      'vibrate',
      'btSettings',
    ]);
  });

  test('recording maps levels and elapsed time', () async {
    hw.recording = Stream.fromIterable([
      {'level': 0.25, 'elapsedMs': 100},
      {'level': 1, 'elapsedMs': 200},
    ]);
    expect(await repo.record().toList(), const [
      RecordingLevel(level: 0.25, elapsed: Duration(milliseconds: 100)),
      RecordingLevel(level: 1, elapsed: Duration(milliseconds: 200)),
    ]);
  });

  test('biometric codes map; an unknown one is failed', () async {
    const t = BiometricPromptText(title: 'a', subtitle: 'b', cancel: 'c');
    for (final o in BiometricOutcome.values) {
      hw.code = o.name;
      expect(await repo.authenticate(t), o);
    }
    hw.code = 'weird';
    expect(await repo.authenticate(t), BiometricOutcome.failed);
    expect(hw.calls.first, 'auth:a|b|c');
  });

  test('volume keys map and unknown ones are dropped', () async {
    hw.keys = Stream.fromIterable(['up', 'x', 'down']);
    expect(await repo.volumeKeys().toList(), [VolumeKey.up, VolumeKey.down]);
  });

  test('headphones forwards the channel stream', () async {
    hw.phones = Stream.fromIterable([false, true]);
    expect(await repo.headphones().toList(), [false, true]);
  });

  test('sensor events map lux, proximity and acceleration', () async {
    dev.events = Stream.fromIterable([
      {
        'light': [120.0],
        'proximity': [5],
        'accelerometer': [0.1, 9.8, 0.2],
      },
      {
        'light': <Object?>[],
        'accelerometer': [1, 2],
      },
    ]);
    expect(await repo.sensors().toList(), const [
      SensorSample(lux: 120, proximityCm: 5, acceleration: [0.1, 9.8, 0.2]),
      SensorSample(),
    ]);
  });

  test('proximity range is read from sensors; absent is null', () async {
    dev.sections['sensors'] = {'proximityMaxCm': 8.0};
    expect(await repo.proximityMaxCm(), 8.0);
    dev.sections['sensors'] = {'proximityMaxCm': null};
    expect(await repo.proximityMaxCm(), isNull);
  });

  test('charging parses plugged: usb true, none false, unknown null', () async {
    dev.sections['battery'] = {
      'plugged': 'usb',
      'currentUa': 500000,
      'voltageMv': 4200,
      'levelPercent': 80,
    };
    expect(
      await repo.charging(),
      const ChargingReading(
        plugged: true,
        currentUa: 500000,
        voltageMv: 4200,
        levelPercent: 80,
      ),
    );
    dev.sections['battery'] = {'plugged': 'none'};
    expect((await repo.charging()).plugged, isFalse);
    dev.sections['battery'] = {'plugged': 'x'};
    expect((await repo.charging()).plugged, isNull);
  });

  test('bluetooth reads wireless.bluetooth.enabled', () async {
    dev.sections['wireless'] = {
      'bluetooth': {'enabled': true},
    };
    expect(await repo.bluetoothOn(), isTrue);
    dev.sections['wireless'] = {
      'bluetooth': {'enabled': false},
    };
    expect(await repo.bluetoothOn(), isFalse);
    dev.sections['wireless'] = {'bluetooth': null};
    expect(await repo.bluetoothOn(), isNull);
  });

  group('usecases', () {
    test('succeed and forward', () async {
      expect(await RunOutput(repo)(const TorchSet(true)), isA<Success<void>>());
      expect(hw.calls, ['torch:true']);
      dev.sections['wireless'] = {
        'bluetooth': {'enabled': true},
      };
      final bt = await ReadBluetooth(repo)(const NoParams());
      expect((bt as Success<bool?>).value, isTrue);
      dev.sections['sensors'] = {'proximityMaxCm': 5};
      final p = await ReadProximityRange(repo)(const NoParams());
      expect((p as Success<double?>).value, 5);
    });

    test('PlayRecording plays then discards', () async {
      await PlayRecording(repo)(const NoParams());
      expect(hw.calls, ['play', 'discard']);
    });

    test('a channel failure is a ResultFailure', () async {
      hw.fail = true;
      const t = BiometricPromptText(title: 'a', subtitle: 'b', cancel: 'c');
      expect(
        await RunOutput(repo)(const ToneStopped()),
        isA<ResultFailure<void>>(),
      );
      expect(
        await AuthenticateFingerprint(repo)(t),
        isA<ResultFailure<BiometricOutcome>>(),
      );
      expect(
        await PlayRecording(repo)(const NoParams()),
        isA<ResultFailure<void>>(),
      );
      expect(
        await DiscardRecording(repo)(const NoParams()),
        isA<ResultFailure<void>>(),
      );
      expect(
        await ReadCharging(repo)(const NoParams()),
        isA<ResultFailure<ChargingReading>>(),
      );
      expect(
        await ReadBluetooth(repo)(const NoParams()),
        isA<ResultFailure<bool?>>(),
      );
      expect(
        await ReadProximityRange(repo)(const NoParams()),
        isA<ResultFailure<double?>>(),
      );
    });
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/microphone_bloc.dart';
import 'package:spectra/features/device_tests/application/sensor_blocs.dart';
import 'package:spectra/features/device_tests/application/signal_access.dart';
import 'package:spectra/features/device_tests/application/volume_keys_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/usecases/play_recording.dart';
import 'package:spectra/features/device_tests/domain/usecases/record_audio.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_sensors.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_volume_keys.dart';

import 'hardware_fakes.dart';
import 'signal_fakes.dart';

Future<void> _tick() => Future<void>.delayed(Duration.zero);

RecordingLevel _level(double l) =>
    RecordingLevel(level: l, elapsed: Duration.zero);

void main() {
  late FakeHardware hw;
  setUp(() => hw = FakeHardware());

  group('MicrophoneBloc', () {
    late FakeSignals signals;
    setUp(() => signals = FakeSignals());

    MicrophoneBloc build() => MicrophoneBloc(
      gateOf(signals, TestPermission.microphone),
      RecordAudio(hw),
      PlayRecording(hw),
      DiscardRecording(hw),
    );

    test('reads the permission when the screen opens', () async {
      signals.current = TestAccess.denied;
      final b = build()..add(const MicrophoneStarted());
      await _tick();
      await _tick();
      expect(b.state.access, SignalAccess.denied);
      await b.close();
    });

    test('a refused permission waits for the app dialog, then asks', () async {
      signals.current = TestAccess.denied;
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.idle);
      expect(b.state.access, SignalAccess.denied);
      b.add(const MicrophoneAllowed());
      await _tick();
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.recording);
      await b.close();
    });

    test('a blocked permission opens the settings', () async {
      signals.current = TestAccess.blocked;
      final b = build()..add(const MicrophoneSettingsRequested());
      await _tick();
      expect(signals.settingsOpened, 1);
      await b.close();
    });

    test('a voice is recorded, played back and left to confirm', () async {
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      hw.recordController
        ..add(_level(.2))
        ..add(_level(.7));
      await _tick();
      expect(b.state.phase, MicrophonePhase.recording);
      expect(b.state.levels, [.2, .7]);
      expect(b.state.peak, .7);
      await hw.recordController.close();
      await _tick();
      await _tick();
      await _tick();
      expect(hw.played, 1);
      expect(b.state.phase, MicrophonePhase.heard);
      await b.close();
    });

    test('silence ends as silent without playing anything', () async {
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      hw.recordController.add(_level(.01));
      await hw.recordController.close();
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.silent);
      expect(hw.played, 0);
      await b.close();
    });

    test('an interrupted recording goes back to idle', () async {
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      hw.recordController.addError(Exception('PlatformException(interrupted)'));
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.idle);
      await b.close();
    });

    test('a microphone that cannot record is unavailable', () async {
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      hw.recordController.addError(unavailableError);
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.unavailable);
      await b.close();
    });

    test('a playback that fails is unavailable', () async {
      hw.playError = unavailableError;
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      hw.recordController.add(_level(.8));
      await hw.recordController.close();
      await _tick();
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.unavailable);
      await b.close();
    });

    test('Repetir drops the recording and starts clean', () async {
      final b = build()..add(const MicrophoneRecordRequested());
      await _tick();
      await _tick();
      hw.recordController.add(_level(.8));
      await _tick();
      b.add(const MicrophoneReset());
      await _tick();
      await _tick();
      expect(b.state.phase, MicrophonePhase.idle);
      expect(b.state.levels, isEmpty);
      expect(hw.discarded, greaterThan(0));
      await b.close();
    });

    test('closing discards the recording', () async {
      final b = build();
      await b.close();
      expect(hw.discarded, 1);
    });
  });

  group('LightBloc', () {
    LightBloc build() => LightBloc(WatchTestSensors(hw));

    Future<void> feed(LightBloc b, List<double> lux) async {
      b.add(const SensorTestStarted());
      await _tick();
      for (final l in lux) {
        hw.sensorsController.add(SensorSample(lux: l));
        await _tick();
      }
    }

    test('covering then lighting passes; each step is marked', () async {
      final b = build();
      await feed(b, [300]);
      expect(b.state.baseline, 300);
      expect(b.state.darkSeen, isFalse);
      expect(b.state.brightSeen, isFalse);
      hw.sensorsController.add(const SensorSample(lux: 2));
      await _tick();
      expect(b.state.darkSeen, isTrue);
      expect(b.state.passed, isFalse);
      hw.sensorsController.add(const SensorSample(lux: 400));
      await _tick();
      expect(b.state.passed, isTrue);
      await b.close();
    });

    test('a dim room cannot show bright and says so', () async {
      final b = build();
      await feed(b, [8]);
      expect(b.state.needsMoreLight, isTrue);
      await b.close();
    });

    test('a drop to a quarter of the baseline counts as a cover', () async {
      final b = build();
      await feed(b, [800, 150]);
      expect(b.state.darkSeen, isTrue);
      await b.close();
    });

    test('a sample without light changes nothing', () async {
      final b = build();
      await feed(b, [300]);
      hw.sensorsController.add(const SensorSample(proximityCm: 1));
      await _tick();
      expect(b.state.lux, 300);
      await b.close();
    });

    test('a stream error reads as unavailable', () async {
      final b = build();
      b.add(const SensorTestStarted());
      await _tick();
      hw.sensorsController.addError(unavailableError);
      await _tick();
      expect(b.state.unavailable, isTrue);
      await b.close();
    });

    test('Repetir forgets what was seen', () async {
      final b = build();
      await feed(b, [300, 1]);
      b.add(const SensorTestReset());
      await _tick();
      expect(b.state.darkSeen, isFalse);
      expect(b.state.lux, isNull);
      await b.close();
    });
  });

  group('ProximityBloc', () {
    ProximityBloc build() =>
        ProximityBloc(WatchTestSensors(hw), ReadProximityRange(hw));

    Future<void> start(ProximityBloc b) async {
      b.add(const SensorTestStarted());
      await _tick();
      await _tick();
    }

    test('near then far passes', () async {
      final b = build();
      await start(b);
      hw.sensorsController.add(const SensorSample(proximityCm: 5));
      await _tick();
      expect(b.state.near, isFalse);
      expect(b.state.farSeen, isFalse);
      hw.sensorsController.add(const SensorSample(proximityCm: 0));
      await _tick();
      expect(b.state.near, isTrue);
      expect(b.state.passed, isFalse);
      hw.sensorsController.add(const SensorSample(proximityCm: 5));
      await _tick();
      expect(b.state.passed, isTrue);
      await b.close();
    });

    test('without a reported range 5 cm is the limit', () async {
      hw.proximityMax = null;
      final b = build();
      await start(b);
      hw.sensorsController.add(const SensorSample(proximityCm: 3));
      await _tick();
      expect(b.state.near, isTrue);
      await b.close();
    });

    test('a failure reading the range is unavailable', () async {
      hw.proximityError = unavailableError;
      final b = build();
      await start(b);
      expect(b.state.unavailable, isTrue);
      await b.close();
    });

    test('a stream error keeps what was seen and reads unavailable', () async {
      final b = build();
      await start(b);
      hw.sensorsController.add(const SensorSample(proximityCm: 0));
      await _tick();
      hw.sensorsController.addError(unavailableError);
      await _tick();
      expect(b.state.nearSeen, isTrue);
      expect(b.state.unavailable, isTrue);
      await b.close();
    });
  });

  group('AccelerometerBloc', () {
    AccelerometerBloc build() => AccelerometerBloc(WatchTestSensors(hw));

    test('passes when every axis swung enough', () async {
      final b = build()..add(const SensorTestStarted());
      await _tick();
      hw.sensorsController.add(const SensorSample(acceleration: [0, 0, 9.8]));
      await _tick();
      expect(b.state.acceleration, [0, 0, 9.8]);
      expect(b.state.passed, isFalse);
      hw.sensorsController.add(const SensorSample(acceleration: [6, 6, 0]));
      await _tick();
      expect(b.state.moved(0), isTrue);
      expect(b.state.moved(2), isTrue);
      expect(b.state.passed, isTrue);
      await b.close();
    });

    test('small shakes do not pass', () async {
      final b = build()..add(const SensorTestStarted());
      await _tick();
      hw.sensorsController
        ..add(const SensorSample(acceleration: [0, 0, 9.8]))
        ..add(const SensorSample(acceleration: [1, 1, 9.5]));
      await _tick();
      expect(b.state.passed, isFalse);
      await b.close();
    });

    test('a stream error reads as unavailable', () async {
      final b = build()..add(const SensorTestStarted());
      await _tick();
      hw.sensorsController.addError(unavailableError);
      await _tick();
      expect(b.state.unavailable, isTrue);
      await b.close();
    });
  });

  group('VolumeKeysBloc', () {
    VolumeKeysBloc build() => VolumeKeysBloc(WatchVolumeKeys(hw));

    test('each key is marked; both pass', () async {
      final b = build()..add(const VolumeKeysListened());
      await _tick();
      hw.keysController.add(VolumeKey.up);
      await _tick();
      expect(b.state.upSeen, isTrue);
      expect(b.state.passed, isFalse);
      hw.keysController.add(VolumeKey.down);
      await _tick();
      expect(b.state.passed, isTrue);
      await b.close();
    });

    test('listening again (after the app resumed) keeps the presses', () async {
      final b = build()..add(const VolumeKeysListened());
      await _tick();
      hw.keysController.add(VolumeKey.up);
      await _tick();
      b.add(const VolumeKeysListened());
      await _tick();
      expect(hw.keyListens, 2);
      expect(b.state.upSeen, isTrue);
      await b.close();
    });

    test('Repetir forgets the presses', () async {
      final b = build()..add(const VolumeKeysListened());
      await _tick();
      hw.keysController.add(VolumeKey.up);
      await _tick();
      b.add(const VolumeKeysReset());
      await _tick();
      expect(b.state.upSeen, isFalse);
      await b.close();
    });

    test('a stream error reads as unavailable', () async {
      final b = build()..add(const VolumeKeysListened());
      await _tick();
      hw.keysController.addError(unavailableError);
      await _tick();
      expect(b.state.unavailable, isTrue);
      await b.close();
    });
  });
}

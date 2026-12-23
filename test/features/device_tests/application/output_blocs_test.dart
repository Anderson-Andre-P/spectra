import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/bluetooth_bloc.dart';
import 'package:spectra/features/device_tests/application/charging_bloc.dart';
import 'package:spectra/features/device_tests/application/fingerprint_bloc.dart';
import 'package:spectra/features/device_tests/application/torch_bloc.dart';
import 'package:spectra/features/device_tests/application/tone_bloc.dart';
import 'package:spectra/features/device_tests/application/vibration_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/usecases/authenticate_fingerprint.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_bluetooth.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_charging.dart';
import 'package:spectra/features/device_tests/domain/usecases/run_output.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_headphones.dart';

import 'hardware_fakes.dart';

const _prompt = BiometricPromptText(title: 'a', subtitle: 'b', cancel: 'c');

void main() {
  late FakeHardware hw;
  setUp(() => hw = FakeHardware());

  group('TorchBloc', () {
    blocTest<TorchBloc, TorchState>(
      'the button turns the LED on, then off',
      build: () => TorchBloc(RunOutput(hw)),
      act: (b) async {
        b.add(const TorchToggled());
        await Future<void>.delayed(Duration.zero);
        b.add(const TorchToggled());
      },
      expect: () => [const TorchState(on: true), const TorchState()],
      verify: (_) =>
          expect(hw.commands, [const TorchSet(true), const TorchSet(false)]),
    );

    blocTest<TorchBloc, TorchState>(
      'a refusal reads as unavailable and keeps the LED off',
      setUp: () => hw.runError = unavailableError,
      build: () => TorchBloc(RunOutput(hw)),
      act: (b) => b.add(const TorchToggled()),
      expect: () => [const TorchState(unavailable: true)],
    );

    test('closing turns a lit LED off', () async {
      final b = TorchBloc(RunOutput(hw))..add(const TorchToggled());
      await b.stream.first;
      await b.close();
      expect(hw.commands.last, const TorchSet(false));
    });
  });

  group('ToneBloc', () {
    ToneBloc build([ToneOutput o = ToneOutput.speaker]) =>
        ToneBloc(o, RunOutput(hw), WatchHeadphones(hw));

    blocTest<ToneBloc, ToneState>(
      'plays on the output it was made for, then stops',
      build: () => build(ToneOutput.earpiece),
      act: (b) async {
        b.add(const TonePressed());
        await Future<void>.delayed(Duration.zero);
        b.add(const TonePressed());
      },
      expect: () => [const ToneState(playing: true), const ToneState()],
      verify: (_) => expect(hw.commands, [
        const ToneStarted(ToneOutput.earpiece),
        const ToneStopped(),
      ]),
    );

    blocTest<ToneBloc, ToneState>(
      'headphones block the test and stop a playing tone',
      build: build,
      act: (b) async {
        b.add(const ToneWatchStarted());
        b.add(const TonePressed());
        await Future<void>.delayed(Duration.zero);
        hw.headphonesController.add(true);
        await Future<void>.delayed(Duration.zero);
        b.add(const TonePressed());
      },
      skip: 1,
      expect: () => [const ToneState(headphones: true)],
      verify: (_) {
        expect(hw.commands.whereType<ToneStopped>(), hasLength(1));
        expect(hw.commands.whereType<ToneStarted>(), hasLength(1));
      },
    );

    blocTest<ToneBloc, ToneState>(
      'a headphones stream error is read as none connected',
      build: build,
      act: (b) async {
        b.add(const ToneWatchStarted());
        await Future<void>.delayed(Duration.zero);
        hw.headphonesController.addError(unavailableError);
      },
      expect: () => [const ToneState()],
    );

    blocTest<ToneBloc, ToneState>(
      'a refused tone reads as unavailable',
      setUp: () => hw.runError = unavailableError,
      build: build,
      act: (b) => b.add(const TonePressed()),
      expect: () => [const ToneState(unavailable: true)],
    );

    test('closing stops a playing tone', () async {
      final b = build()..add(const TonePressed());
      await b.stream.first;
      await b.close();
      expect(hw.commands.last, const ToneStopped());
    });
  });

  group('VibrationBloc', () {
    blocTest<VibrationBloc, VibrationState>(
      'vibrates while the pattern lasts',
      build: () => VibrationBloc(RunOutput(hw), patternLength: Duration.zero),
      act: (b) => b.add(const VibrateRequested()),
      wait: const Duration(milliseconds: 10),
      expect: () => [
        const VibrationState(vibrating: true, played: true),
        const VibrationState(played: true),
      ],
      verify: (_) => expect(hw.commands, [const VibrationStarted()]),
    );

    blocTest<VibrationBloc, VibrationState>(
      'a phone without a vibrator reads as unavailable',
      setUp: () => hw.runError = unavailableError,
      build: () => VibrationBloc(RunOutput(hw), patternLength: Duration.zero),
      act: (b) => b.add(const VibrateRequested()),
      expect: () => [const VibrationState(unavailable: true)],
    );

    test('a tap while it vibrates is dropped', () async {
      final b = VibrationBloc(
        RunOutput(hw),
        patternLength: const Duration(milliseconds: 20),
      )..add(const VibrateRequested());
      b.add(const VibrateRequested());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(hw.commands, hasLength(1));
      await b.close();
    });
  });

  group('ChargingBloc', () {
    ChargingBloc build() => ChargingBloc(
      ReadCharging(hw),
      interval: const Duration(milliseconds: 5),
    );

    test('plugged then unplugged passes', () async {
      final b = build()..add(const ChargingStarted());
      hw.chargingNow = const ChargingReading(plugged: false);
      await Future<void>.delayed(const Duration(milliseconds: 12));
      expect(b.state.connectedSeen, isFalse);
      hw.chargingNow = const ChargingReading(plugged: true, levelPercent: 80);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.connectedSeen, isTrue);
      expect(b.state.passed, isFalse);
      hw.chargingNow = const ChargingReading(plugged: false);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.passed, isTrue);
      await b.close();
    });

    test('unplugged before any plug does not count as removed', () async {
      final b = build()..add(const ChargingStarted());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(b.state.removedSeen, isFalse);
      await b.close();
    });

    test('Repetir forgets what was seen', () async {
      hw.chargingNow = const ChargingReading(plugged: true);
      final b = build()..add(const ChargingStarted());
      await Future<void>.delayed(const Duration(milliseconds: 12));
      expect(b.state.connectedSeen, isTrue);
      hw.chargingNow = const ChargingReading(plugged: false);
      b.add(const ChargingReset());
      await Future<void>.delayed(const Duration(milliseconds: 12));
      expect(b.state.connectedSeen, isFalse);
      await b.close();
    });

    blocTest<ChargingBloc, ChargingState>(
      'a failed read or an unknown plug state reads as unavailable',
      setUp: () => hw.chargingError = unavailableError,
      build: build,
      act: (b) => b.add(const ChargingStarted()),
      expect: () => [const ChargingState(unavailable: true)],
    );

    blocTest<ChargingBloc, ChargingState>(
      'a reading without a plug state is unavailable',
      setUp: () => hw.chargingNow = const ChargingReading(),
      build: build,
      act: (b) => b.add(const ChargingStarted()),
      expect: () => [
        const ChargingState(reading: ChargingReading(), unavailable: true),
      ],
    );
  });

  group('BluetoothBloc', () {
    BluetoothBloc build() => BluetoothBloc(
      ReadBluetooth(hw),
      RunOutput(hw),
      interval: const Duration(milliseconds: 5),
    );

    blocTest<BluetoothBloc, BluetoothState>(
      'an adapter that is on passes at once',
      build: build,
      act: (b) => b.add(const BluetoothStarted()),
      expect: () => [const BluetoothState(on: true)],
    );

    test('an adapter that is off is read again until it is on', () async {
      hw.bluetooth = false;
      final b = build()..add(const BluetoothStarted());
      await Future<void>.delayed(const Duration(milliseconds: 12));
      expect(b.state.on, isFalse);
      hw.bluetooth = true;
      await Future<void>.delayed(const Duration(milliseconds: 12));
      expect(b.state.on, isTrue);
      await b.close();
    });

    blocTest<BluetoothBloc, BluetoothState>(
      'a phone that cannot tell is unavailable',
      setUp: () => hw.bluetooth = null,
      build: build,
      act: (b) => b.add(const BluetoothStarted()),
      expect: () => [const BluetoothState(unavailable: true)],
    );

    blocTest<BluetoothBloc, BluetoothState>(
      '"Ativar" opens the system settings',
      build: build,
      act: (b) => b.add(const BluetoothSettingsRequested()),
      verify: (_) => expect(hw.commands, [const BluetoothSettingsOpened()]),
    );
  });

  group('FingerprintBloc', () {
    FingerprintBloc build() => FingerprintBloc(AuthenticateFingerprint(hw));

    for (final (outcome, phase) in [
      (BiometricOutcome.success, FingerprintPhase.recognized),
      (BiometricOutcome.failed, FingerprintPhase.rejected),
      (BiometricOutcome.lockout, FingerprintPhase.rejected),
      (BiometricOutcome.canceled, FingerprintPhase.idle),
      (BiometricOutcome.noneEnrolled, FingerprintPhase.noneEnrolled),
      (BiometricOutcome.unavailable, FingerprintPhase.unavailable),
    ]) {
      blocTest<FingerprintBloc, FingerprintState>(
        '${outcome.name} ends as ${phase.name}',
        setUp: () => hw.outcome = outcome,
        build: build,
        act: (b) => b.add(const FingerprintScanRequested(_prompt)),
        expect: () => [
          const FingerprintState(phase: FingerprintPhase.scanning),
          FingerprintState(phase: phase),
        ],
        verify: (_) => expect(hw.prompt, _prompt),
      );
    }

    blocTest<FingerprintBloc, FingerprintState>(
      'Repetir goes back to the start',
      build: build,
      act: (b) async {
        b.add(const FingerprintScanRequested(_prompt));
        await Future<void>.delayed(Duration.zero);
        b.add(const FingerprintReset());
      },
      skip: 2,
      expect: () => [const FingerprintState()],
    );

    blocTest<FingerprintBloc, FingerprintState>(
      'a failure reads as unavailable',
      setUp: () => hw.authError = unavailableError,
      build: build,
      act: (b) => b.add(const FingerprintScanRequested(_prompt)),
      expect: () => [
        const FingerprintState(phase: FingerprintPhase.scanning),
        const FingerprintState(phase: FingerprintPhase.unavailable),
      ],
    );
  });
}

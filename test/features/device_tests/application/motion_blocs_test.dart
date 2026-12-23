import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/compass_bloc.dart';
import 'package:spectra/features/device_tests/application/gyroscope_bloc.dart';
import 'package:spectra/features/device_tests/application/orientation_bloc.dart';
import 'package:spectra/features/device_tests/application/power_button_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/motion_readings.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_motion.dart';

import 'signal_fakes.dart';

CompassReading _at(double deg) => CompassReading(
  headingDeg: deg,
  fieldUt: 48,
  accuracy: CompassAccuracy.high,
);

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeMotion repo;
  setUp(() => repo = FakeMotion());

  group('CompassBloc', () {
    CompassBloc build() => CompassBloc(WatchCompass(repo));

    blocTest<CompassBloc, CompassState>(
      'counts the turn the short way round and passes at 90 degrees',
      build: build,
      act: (b) async {
        b.add(const CompassStarted());
        await _tick();
        for (final deg in [350.0, 350.4, 20.0, 60.0, 100.0]) {
          repo.compassController.add(_at(deg));
          await _tick();
        }
      },
      expect: () => [
        CompassState(reading: _at(350), referenceDeg: 350),
        // 0.4 degrees is noise: heading moves, the reference does not.
        CompassState(reading: _at(350.4), referenceDeg: 350),
        CompassState(reading: _at(20), turnedDeg: 30, referenceDeg: 20),
        CompassState(reading: _at(60), turnedDeg: 70, referenceDeg: 60),
        CompassState(reading: _at(100), turnedDeg: 110, referenceDeg: 100),
      ],
      verify: (b) => expect(b.state.passed, isTrue),
    );

    blocTest<CompassBloc, CompassState>(
      'a small turn does not pass',
      build: build,
      act: (b) async {
        b.add(const CompassStarted());
        await _tick();
        repo.compassController
          ..add(_at(10))
          ..add(_at(40));
      },
      verify: (b) => expect(b.state.passed, isFalse),
    );

    blocTest<CompassBloc, CompassState>(
      'reset forgets the turn and keeps listening',
      build: build,
      seed: () =>
          CompassState(reading: _at(40), turnedDeg: 100, referenceDeg: 40),
      act: (b) async {
        b.add(const CompassReset());
        await _tick();
        repo.compassController.add(_at(80));
      },
      expect: () => [
        CompassState(reading: _at(40)),
        CompassState(reading: _at(80), referenceDeg: 80),
      ],
    );

    blocTest<CompassBloc, CompassState>(
      'a stream error says failed',
      build: build,
      act: (b) async {
        b.add(const CompassStarted());
        await _tick();
        repo.compassController.addError(unavailable);
      },
      expect: () => [const CompassState(failed: true)],
    );

    blocTest<CompassBloc, CompassState>(
      'pausing stops listening',
      build: build,
      act: (b) async {
        b.add(const CompassStarted());
        await _tick();
        b.add(const CompassPaused());
        await _tick();
        repo.compassController.add(_at(10));
      },
      expect: () => <CompassState>[],
    );
  });

  group('GyroscopeBloc', () {
    GyroscopeBloc build() => GyroscopeBloc(WatchGyroscope(repo));
    const slow = GyroReading(x: 0.1, y: 0, z: 0);
    const fast = GyroReading(x: 0, y: 2, z: 0);

    blocTest<GyroscopeBloc, GyroscopeState>(
      'keeps the peak rate and passes when fast enough',
      build: build,
      act: (b) async {
        b.add(const GyroscopeStarted());
        await _tick();
        repo.gyroController.add(slow);
        await _tick();
        repo.gyroController.add(fast);
        await _tick();
        repo.gyroController.add(slow);
      },
      expect: () => [
        const GyroscopeState(reading: slow, peakRate: 0.1),
        const GyroscopeState(reading: fast, peakRate: 2),
        const GyroscopeState(reading: slow, peakRate: 2),
      ],
      verify: (b) => expect(b.state.passed, isTrue),
    );

    blocTest<GyroscopeBloc, GyroscopeState>(
      'a slow phone does not pass',
      build: build,
      act: (b) async {
        b.add(const GyroscopeStarted());
        await _tick();
        repo.gyroController.add(slow);
      },
      verify: (b) => expect(b.state.passed, isFalse),
    );

    blocTest<GyroscopeBloc, GyroscopeState>(
      'reset forgets the peak; a stream error says failed',
      build: build,
      seed: () => const GyroscopeState(reading: fast, peakRate: 2),
      act: (b) async {
        b.add(const GyroscopeReset());
        await _tick();
        repo.gyroController.addError(unavailable);
      },
      expect: () => [
        const GyroscopeState(reading: fast),
        const GyroscopeState(reading: fast, failed: true),
      ],
    );

    blocTest<GyroscopeBloc, GyroscopeState>(
      'pausing stops listening',
      build: build,
      act: (b) async {
        b.add(const GyroscopeStarted());
        await _tick();
        b.add(const GyroscopePaused());
        await _tick();
        repo.gyroController.add(fast);
      },
      expect: () => <GyroscopeState>[],
    );
  });

  group('OrientationBloc', () {
    OrientationBloc build() => OrientationBloc(WatchOrientation(repo));

    blocTest<OrientationBloc, OrientationState>(
      'passes after portrait and landscape; flat is not an orientation',
      build: build,
      act: (b) async {
        b.add(const OrientationStarted());
        await _tick();
        for (final o in [
          ScreenOrientation.portrait,
          ScreenOrientation.flat,
          ScreenOrientation.landscapeRight,
        ]) {
          repo.orientationController.add(o);
          await _tick();
        }
      },
      expect: () => [
        const OrientationState(
          current: ScreenOrientation.portrait,
          seen: {ScreenOrientation.portrait},
        ),
        const OrientationState(
          current: ScreenOrientation.flat,
          seen: {ScreenOrientation.portrait},
        ),
        const OrientationState(
          current: ScreenOrientation.landscapeRight,
          seen: {ScreenOrientation.portrait, ScreenOrientation.landscapeRight},
        ),
      ],
      verify: (b) {
        expect(b.state.passed, isTrue);
        expect(b.state.sawPortrait, isTrue);
        expect(b.state.sawLandscape, isTrue);
      },
    );

    test(
      'portrait alone does not pass; reverse portrait counts as portrait',
      () {
        expect(
          const OrientationState(seen: {ScreenOrientation.portrait}).passed,
          isFalse,
        );
        expect(
          const OrientationState(
            seen: {
              ScreenOrientation.reversePortrait,
              ScreenOrientation.landscapeLeft,
            },
          ).passed,
          isTrue,
        );
      },
    );

    blocTest<OrientationBloc, OrientationState>(
      'reset, error and pause',
      build: build,
      seed: () => const OrientationState(
        current: ScreenOrientation.portrait,
        seen: {ScreenOrientation.portrait},
      ),
      act: (b) async {
        b.add(const OrientationReset());
        await _tick();
        repo.orientationController.addError(unavailable);
        await _tick();
        b.add(const OrientationPaused());
      },
      expect: () => [
        const OrientationState(current: ScreenOrientation.portrait),
        const OrientationState(
          current: ScreenOrientation.portrait,
          failed: true,
        ),
      ],
    );
  });

  group('PowerButtonBloc', () {
    PowerButtonBloc build() => PowerButtonBloc(WatchPowerButton(repo));

    blocTest<PowerButtonBloc, PowerButtonState>(
      'passes when the screen turns off and on again',
      build: build,
      act: (b) async {
        b.add(const PowerButtonStarted());
        await _tick();
        repo.powerController.add(ScreenPowerEvent.screenOff);
        await _tick();
        repo.powerController.add(ScreenPowerEvent.screenOn);
      },
      expect: () => [
        const PowerButtonState(screenOffSeen: true),
        const PowerButtonState(screenOffSeen: true, screenOnSeen: true),
      ],
      verify: (b) => expect(b.state.passed, isTrue),
    );

    blocTest<PowerButtonBloc, PowerButtonState>(
      'an "on" before any "off" is not a press',
      build: build,
      act: (b) async {
        b.add(const PowerButtonStarted());
        await _tick();
        repo.powerController.add(ScreenPowerEvent.screenOn);
      },
      expect: () => [const PowerButtonState()],
      verify: (b) => expect(b.state.passed, isFalse),
    );

    blocTest<PowerButtonBloc, PowerButtonState>(
      'reset starts over; a stream error says failed',
      build: build,
      seed: () =>
          const PowerButtonState(screenOffSeen: true, screenOnSeen: true),
      act: (b) async {
        b.add(const PowerButtonReset());
        await _tick();
        repo.powerController.addError(unavailable);
      },
      expect: () => [
        const PowerButtonState(),
        const PowerButtonState(failed: true),
      ],
    );
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/camera_test_bloc.dart';
import 'package:spectra/features/device_tests/application/haptics_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/action_outcomes.dart';
import 'package:spectra/features/device_tests/domain/usecases/test_actions_usecases.dart';

import 'signal_fakes.dart';

void main() {
  late FakeActions repo;
  setUp(() => repo = FakeActions());

  group('CameraTestBloc', () {
    CameraTestBloc build([CameraFacing facing = CameraFacing.rear]) =>
        CameraTestBloc(facing, CaptureCamera(repo));

    blocTest<CameraTestBloc, CameraTestState>(
      'opens the camera it was made for and passes with a picture',
      build: () => build(CameraFacing.front),
      act: (b) => b.add(const CameraOpened()),
      expect: () => [
        const CameraTestState(phase: CameraTestPhase.opening),
        const CameraTestState(
          phase: CameraTestPhase.done,
          outcome: CameraOutcome.ok,
        ),
      ],
      verify: (b) {
        expect(repo.facings, [CameraFacing.front]);
        expect(b.state.passed, isTrue);
      },
    );

    blocTest<CameraTestBloc, CameraTestState>(
      'leaving the camera without a picture does not pass',
      setUp: () => repo.outcome = CameraOutcome.cancelled,
      build: build,
      act: (b) => b.add(const CameraOpened()),
      verify: (b) {
        expect(b.state.outcome, CameraOutcome.cancelled);
        expect(b.state.passed, isFalse);
      },
    );

    blocTest<CameraTestBloc, CameraTestState>(
      'a failure reads as unavailable',
      setUp: () => repo.error = unavailable,
      build: build,
      act: (b) => b.add(const CameraOpened()),
      verify: (b) => expect(b.state.outcome, CameraOutcome.unavailable),
    );

    blocTest<CameraTestBloc, CameraTestState>(
      'a second tap while the camera is open is ignored',
      setUp: () => repo.hold = Completer<void>(),
      build: build,
      act: (b) async {
        b.add(const CameraOpened());
        await Future<void>.delayed(Duration.zero);
        b.add(const CameraOpened());
        await Future<void>.delayed(Duration.zero);
        repo.hold!.complete();
      },
      verify: (_) => expect(repo.facings, hasLength(1)),
    );

    blocTest<CameraTestBloc, CameraTestState>(
      'can open again after it ended',
      build: build,
      act: (b) async {
        b.add(const CameraOpened());
        await Future<void>.delayed(Duration.zero);
        b.add(const CameraOpened());
      },
      verify: (_) => expect(repo.facings, hasLength(2)),
    );
  });

  group('HapticsBloc', () {
    blocTest<HapticsBloc, HapticsState>(
      'remembers each effect played',
      build: () => HapticsBloc(PlayHaptic(repo)),
      act: (b) async {
        b.add(const HapticPlayed(HapticEffect.tick));
        await Future<void>.delayed(Duration.zero);
        b.add(const HapticPlayed(HapticEffect.strong));
      },
      expect: () => [
        const HapticsState(
          last: HapticEffect.tick,
          played: {HapticEffect.tick},
        ),
        const HapticsState(
          last: HapticEffect.strong,
          played: {HapticEffect.tick, HapticEffect.strong},
        ),
      ],
      verify: (_) =>
          expect(repo.effects, [HapticEffect.tick, HapticEffect.strong]),
    );

    blocTest<HapticsBloc, HapticsState>(
      'a phone without a vibrator says failed',
      setUp: () => repo.error = unavailable,
      build: () => HapticsBloc(PlayHaptic(repo)),
      act: (b) => b.add(const HapticPlayed(HapticEffect.light)),
      expect: () => [
        const HapticsState(last: HapticEffect.light, failed: true),
      ],
    );

    blocTest<HapticsBloc, HapticsState>(
      'a tap while an effect plays is dropped',
      setUp: () => repo.hold = Completer<void>(),
      build: () => HapticsBloc(PlayHaptic(repo)),
      act: (b) async {
        b.add(const HapticPlayed(HapticEffect.medium));
        await Future<void>.delayed(Duration.zero);
        b.add(const HapticPlayed(HapticEffect.doubleTick));
        await Future<void>.delayed(Duration.zero);
        repo.hold!.complete();
      },
      verify: (_) => expect(repo.effects, [HapticEffect.medium]),
    );
  });
}

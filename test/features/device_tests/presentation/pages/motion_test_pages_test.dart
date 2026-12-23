import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/camera_test_bloc.dart';
import 'package:spectra/features/device_tests/application/compass_bloc.dart';
import 'package:spectra/features/device_tests/application/gyroscope_bloc.dart';
import 'package:spectra/features/device_tests/application/haptics_bloc.dart';
import 'package:spectra/features/device_tests/application/orientation_bloc.dart';
import 'package:spectra/features/device_tests/application/power_button_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/action_outcomes.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/motion_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/usecases/test_actions_usecases.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_motion.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/camera_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/compass_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/gyroscope_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/haptics_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/power_button_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/rotation_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_actions.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/haptic_pills_visual.dart';

import '../../application/signal_fakes.dart';
import 'test_page_harness.dart';

const _s = DeviceTestsStringsPt();

Future<void> _tick(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pump();
}

/// A motion port that can be listened to again, as "Repetir" does.
class _ReusableMotion extends FakeMotion {
  final orientations = StreamController<ScreenOrientation>.broadcast();

  @override
  Stream<ScreenOrientation> orientation() => orientations.stream;
}

void main() {
  late FakeMotion motion;
  late FakeActions actions;
  setUp(() {
    motion = FakeMotion();
    actions = FakeActions();
  });

  group('compass', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.compass,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<CompassBloc>(
          create: (_) =>
              CompassBloc(WatchCompass(motion))..add(const CompassStarted()),
        ),
      ],
      page: (calls) => CompassTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets(
        'shows the heading and the field (${dark ? 'dark' : 'light'})',
        (tester) async {
          await pump(tester, dark: dark);
          await _tick(tester);
          expect(find.text(_s.compassWaiting), findsOneWidget);
          motion.compassController.add(
            const CompassReading(
              headingDeg: 32,
              fieldUt: 42,
              accuracy: CompassAccuracy.high,
            ),
          );
          await _tick(tester);
          expect(find.text(_s.compassHeading('NE', 32)), findsOneWidget);
          expect(find.text('42 µT'), findsOneWidget);
          expect(
            find.text(_s.compassAccuracy(CompassAccuracy.high)),
            findsOneWidget,
          );
          expect(find.text(_s.question(DeviceTest.compass)), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('east and west follow the language in a pair', (tester) async {
      await pump(tester);
      await _tick(tester);
      motion.compassController.add(
        const CompassReading(
          headingDeg: 300,
          fieldUt: 40,
          accuracy: CompassAccuracy.medium,
        ),
      );
      await _tick(tester);
      // Noroeste, not "NO" read as "N + L".
      expect(find.text(_s.compassHeading('NO', 300)), findsOneWidget);
      expect(
        find.text(_s.compassAccuracy(CompassAccuracy.medium)),
        findsOneWidget,
      );
    });

    testWidgets('a stream error says it is unavailable', (tester) async {
      await pump(tester);
      await _tick(tester);
      motion.compassController.addError(unavailable);
      await _tick(tester);
      expect(find.text(_s.unavailableDetail), findsOneWidget);
    });

    testWidgets('"Passou" and "Falhou" save the result', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.compass]?.result, TestResult.failed);
    });

    testWidgets('"Passou" saves a pass', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.passed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.compass]?.result, TestResult.passed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      await _tick(tester);
      motion.compassController.add(
        const CompassReading(
          headingDeg: 32,
          fieldUt: 42,
          accuracy: CompassAccuracy.high,
        ),
      );
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('gyroscope', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.gyroscope,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<GyroscopeBloc>(
          create: (_) =>
              GyroscopeBloc(WatchGyroscope(motion))
                ..add(const GyroscopeStarted()),
        ),
      ],
      page: (calls) => GyroscopeTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('shows the rate of each axis (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, dark: dark);
        await _tick(tester);
        expect(find.text(_s.gyroIdle), findsOneWidget);
        motion.gyroController.add(const GyroReading(x: 0, y: 0.12, z: -0.04));
        await _tick(tester);
        expect(find.text('0,00 rad/s'), findsOneWidget);
        expect(find.text('0,12 rad/s'), findsOneWidget);
        expect(find.text('−0,04 rad/s'), findsOneWidget);
        expect(find.text(_s.axesTitle.toUpperCase()), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a fast turn says the rotation was detected', (tester) async {
      await pump(tester);
      await _tick(tester);
      motion.gyroController.add(const GyroReading(x: 0, y: 0, z: 2));
      await _tick(tester);
      expect(find.text(_s.gyroDone), findsOneWidget);
    });

    testWidgets('a stream error says it is unavailable', (tester) async {
      await pump(tester);
      await _tick(tester);
      motion.gyroController.addError(unavailable);
      await _tick(tester);
      expect(find.text(_s.unavailableDetail), findsOneWidget);
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.gyroscope]?.result, TestResult.failed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('rotation', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.rotation,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<OrientationBloc>(
          create: (_) =>
              OrientationBloc(WatchOrientation(motion))
                ..add(const OrientationStarted()),
        ),
      ],
      page: (calls) => RotationTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('follows the phone (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, dark: dark);
        await _tick(tester);
        expect(find.text(_s.rotationTurn), findsOneWidget);
        motion.orientationController.add(ScreenOrientation.portrait);
        await _tick(tester);
        // The title and the card both read "Retrato".
        expect(find.text(_s.rotationPortrait), findsNWidgets(2));
        expect(find.text(_s.volumeDetected), findsOneWidget);
        expect(find.text(_s.volumeWaiting), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('passes by itself once upright and on its side', (
      tester,
    ) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      motion.orientationController
        ..add(ScreenOrientation.portrait)
        ..add(ScreenOrientation.landscapeRight);
      await _tick(tester);
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.rotation]?.result, TestResult.passed);
      expect(find.byType(TestResultView), findsOneWidget);
    });

    testWidgets('"Repetir" on the result starts over', (tester) async {
      final reusable = _ReusableMotion();
      motion = reusable;
      await pump(tester);
      await _tick(tester);
      reusable.orientations
        ..add(ScreenOrientation.portrait)
        ..add(ScreenOrientation.landscapeLeft);
      await _tick(tester);
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_s.retry));
      await _tick(tester);
      expect(find.text(_s.volumeWaiting), findsNWidgets(2));
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.rotation]?.result, TestResult.failed);
    });

    testWidgets('a stream error says it is unavailable', (tester) async {
      await pump(tester);
      await _tick(tester);
      motion.orientationController.addError(unavailable);
      await _tick(tester);
      expect(find.text(_s.unavailableDetail), findsOneWidget);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('power button', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.powerButton,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<PowerButtonBloc>(
          create: (_) =>
              PowerButtonBloc(WatchPowerButton(motion))
                ..add(const PowerButtonStarted()),
        ),
      ],
      page: (calls) => PowerButtonTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets(
        'waits for the screen to go off and on (${dark ? 'dark' : 'light'})',
        (tester) async {
          await pump(tester, dark: dark);
          await _tick(tester);
          expect(find.text(_s.powerPress), findsOneWidget);
          motion.powerController.add(ScreenPowerEvent.screenOff);
          await _tick(tester);
          expect(find.text(_s.powerWake), findsOneWidget);
          expect(find.text(_s.volumeDetected), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('passes once the screen came back on', (tester) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      motion.powerController
        ..add(ScreenPowerEvent.screenOff)
        ..add(ScreenPowerEvent.screenOn);
      await _tick(tester);
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.powerButton]?.result, TestResult.passed);
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.powerButton]?.result, TestResult.failed);
    });

    testWidgets('a stream error says it is unavailable', (tester) async {
      await pump(tester);
      await _tick(tester);
      motion.powerController.addError(unavailable);
      await _tick(tester);
      expect(find.text(_s.unavailableDetail), findsOneWidget);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('cameras', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester,
      CameraFacing facing, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: facing == CameraFacing.rear
          ? DeviceTest.rearCamera
          : DeviceTest.frontCamera,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<CameraTestBloc>(
          create: (_) => CameraTestBloc(facing, CaptureCamera(actions)),
        ),
      ],
      page: (calls) => CameraTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final facing in CameraFacing.values) {
      for (final dark in [false, true]) {
        testWidgets(
          '${facing.name} opens the system camera (${dark ? 'dark' : 'light'})',
          (tester) async {
            await pump(tester, facing, dark: dark);
            expect(
              find.text(
                facing == CameraFacing.rear
                    ? _s.cameraRearReady
                    : _s.cameraFrontReady,
              ),
              findsOneWidget,
            );
            await _tap(tester, find.byKey(CameraTestPage.takeKey));
            await _tick(tester);
            expect(actions.facings, [facing]);
            expect(find.text(_s.cameraTaken), findsOneWidget);
            expect(find.text(_s.cameraAgain), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('a cancelled camera says no photo was taken', (tester) async {
      actions.outcome = CameraOutcome.cancelled;
      await pump(tester, CameraFacing.rear);
      await _tap(tester, find.byKey(CameraTestPage.takeKey));
      await _tick(tester);
      expect(find.text(_s.cameraCancelled), findsOneWidget);
    });

    testWidgets('no camera app says it is unavailable', (tester) async {
      actions.outcome = CameraOutcome.unavailable;
      await pump(tester, CameraFacing.front);
      await _tap(tester, find.byKey(CameraTestPage.takeKey));
      await _tick(tester);
      expect(find.text(_s.unavailableDetail), findsOneWidget);
    });

    testWidgets('the button is off while the camera is open', (tester) async {
      final hold = actions.hold = Completer<void>();
      await pump(tester, CameraFacing.rear);
      await _tap(tester, find.byKey(CameraTestPage.takeKey));
      await tester.pump();
      expect(find.text(_s.cameraOpening), findsOneWidget);
      final button = tester.widget<TestActionButton>(
        find.byKey(CameraTestPage.takeKey),
      );
      expect(button.onPressed, isNull);
      hold.complete();
      await _tick(tester);
    });

    testWidgets('"Passou" saves a pass for the right test', (tester) async {
      final (results, _) = await pump(tester, CameraFacing.front);
      await _tap(tester, find.text(_s.passed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.frontCamera]?.result, TestResult.passed);
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester, CameraFacing.rear);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.rearCamera]?.result, TestResult.failed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, CameraFacing.rear, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('haptics', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.haptics,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<HapticsBloc>(
          create: (_) => HapticsBloc(PlayHaptic(actions)),
        ),
      ],
      page: (calls) => HapticsTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('a pill plays its effect (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, dark: dark);
        expect(find.text(_s.hapticsIdle), findsOneWidget);
        await _tap(tester, find.text(_s.hapticLabel(HapticEffect.strong)));
        await _tick(tester);
        expect(actions.effects, [HapticEffect.strong]);
        final pills = tester.widget<HapticPillsVisual>(
          find.byType(HapticPillsVisual),
        );
        expect(
          pills.selected,
          HapticEffect.values.indexOf(HapticEffect.strong),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('"Tocar efeito" plays the medium one first, then the chosen', (
      tester,
    ) async {
      await pump(tester);
      await _tap(tester, find.byKey(HapticsTestPage.playKey));
      await _tick(tester);
      await _tap(tester, find.text(_s.hapticLabel(HapticEffect.light)));
      await _tick(tester);
      await _tap(tester, find.byKey(HapticsTestPage.playKey));
      await _tick(tester);
      expect(actions.effects, [
        HapticEffect.medium,
        HapticEffect.light,
        HapticEffect.light,
      ]);
    });

    testWidgets('a phone that cannot vibrate says so', (tester) async {
      actions.error = unavailable;
      await pump(tester);
      await _tap(tester, find.text(_s.hapticLabel(HapticEffect.tick)));
      await _tick(tester);
      expect(find.text(_s.hapticsFailed), findsOneWidget);
    });

    testWidgets('"Passou" and "Falhou" save the result', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.passed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.haptics]?.result, TestResult.passed);
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.haptics]?.result, TestResult.failed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });
}

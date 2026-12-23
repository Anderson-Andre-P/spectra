import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/application/bluetooth_bloc.dart';
import 'package:spectra/features/device_tests/application/charging_bloc.dart';
import 'package:spectra/features/device_tests/application/fingerprint_bloc.dart';
import 'package:spectra/features/device_tests/application/microphone_bloc.dart';
import 'package:spectra/features/device_tests/application/sensor_blocs.dart';
import 'package:spectra/features/device_tests/application/tone_bloc.dart';
import 'package:spectra/features/device_tests/application/torch_bloc.dart';
import 'package:spectra/features/device_tests/application/vibration_bloc.dart';
import 'package:spectra/features/device_tests/application/volume_keys_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/usecases/authenticate_fingerprint.dart';
import 'package:spectra/features/device_tests/domain/usecases/play_recording.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_bluetooth.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_charging.dart';
import 'package:spectra/features/device_tests/domain/usecases/record_audio.dart';
import 'package:spectra/features/device_tests/domain/usecases/run_output.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_headphones.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_sensors.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_volume_keys.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/accelerometer_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/bluetooth_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/charging_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/fingerprint_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/flashlight_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/light_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/microphone_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/proximity_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/tone_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/vibration_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/volume_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';

import '../../application/hardware_fakes.dart';
import '../../application/signal_fakes.dart';
import 'test_page_harness.dart';

const _s = DeviceTestsStringsPt();

/// The usecases of one [FakeHardware].
final class _Uc {
  _Uc(this.hw) : run = RunOutput(hw);

  final FakeHardware hw;
  final RunOutput run;
  late final sensors = WatchTestSensors(hw);
}

Future<void> _tick(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pump();
}

void main() {
  late FakeHardware hw;
  late _Uc uc;
  setUp(() {
    hw = FakeHardware();
    uc = _Uc(hw);
  });

  group('flashlight', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.flashlight,
      dark: dark,
      textScale: textScale,
      providers: [BlocProvider<TorchBloc>(create: (_) => TorchBloc(uc.run))],
      page: (calls) => FlashlightTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('renders (${dark ? 'dark' : 'light'})', (tester) async {
        await pump(tester, dark: dark);
        expect(find.text(_s.torchOff), findsOneWidget);
        expect(
          find.text(_s.instruction(DeviceTest.flashlight)),
          findsOneWidget,
        );
        expect(find.text(_s.torchTurnOn), findsOneWidget);
        expect(find.text(_s.question(DeviceTest.flashlight)), findsOneWidget);
        expect(find.text(_s.passed), findsOneWidget);
        expect(find.text(_s.failed), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the button lights the LED and the title follows', (
      tester,
    ) async {
      await pump(tester);
      await _tap(tester, find.byKey(FlashlightTestPage.toggleKey));
      await _tick(tester);
      expect(find.text(_s.torchOn), findsOneWidget);
      expect(find.text(_s.torchTurnOff), findsOneWidget);
      expect(hw.commands, [const TorchSet(true)]);
    });

    testWidgets('"Passou" and "Falhou" save and show the result', (
      tester,
    ) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.flashlight]?.result, TestResult.failed);
      expect(find.byType(TestResultView), findsOneWidget);
    });

    testWidgets('a phone without a torch disables the button', (tester) async {
      hw.runError = unavailableError;
      await pump(tester);
      await _tap(tester, find.byKey(FlashlightTestPage.toggleKey));
      await _tick(tester);
      expect(find.text(_s.unavailableDetail), findsOneWidget);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('tone', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester,
      DeviceTest test, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: test,
      dark: dark,
      providers: [
        BlocProvider<ToneBloc>(
          create: (_) => ToneBloc(
            test == DeviceTest.earpiece
                ? ToneOutput.earpiece
                : ToneOutput.speaker,
            uc.run,
            WatchHeadphones(hw),
          )..add(const ToneWatchStarted()),
        ),
      ],
      page: (calls) => ToneTestPage(
        test: test,
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final test in [DeviceTest.loudspeaker, DeviceTest.earpiece]) {
      for (final dark in [false, true]) {
        testWidgets(
          '${test.name} renders and plays (${dark ? 'dark' : 'light'})',
          (tester) async {
            await pump(tester, test, dark: dark);
            expect(find.text(_s.toneIdle), findsOneWidget);
            await _tap(tester, find.byKey(ToneTestPage.playKey));
            await _tick(tester);
            expect(
              find.text(
                test == DeviceTest.earpiece
                    ? _s.earpiecePlaying
                    : _s.tonePlaying,
              ),
              findsOneWidget,
            );
            expect(find.text(_s.toneStop), findsOneWidget);
            expect(hw.commands.single, isA<ToneStarted>());
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('headphones ask to be removed and block the button', (
      tester,
    ) async {
      await pump(tester, DeviceTest.loudspeaker);
      await _tick(tester);
      hw.headphonesController.add(true);
      await _tick(tester);
      expect(find.text(_s.headphonesNotice), findsOneWidget);
      await tester.tap(find.byKey(ToneTestPage.playKey), warnIfMissed: false);
      await tester.pump();
      expect(hw.commands, isEmpty);
    });
  });

  group('vibration', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.vibration,
      dark: dark,
      providers: [
        BlocProvider<VibrationBloc>(
          create: (_) => VibrationBloc(uc.run, patternLength: Duration.zero),
        ),
      ],
      page: (calls) => VibrationTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('renders and vibrates (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, dark: dark);
        expect(find.text(_s.vibrationIdle), findsOneWidget);
        expect(find.text(_s.vibrationLength), findsOneWidget);
        await _tap(tester, find.byKey(VibrationTestPage.vibrateKey));
        await _tick(tester);
        await tester.pump(const Duration(milliseconds: 1));
        expect(hw.commands, [const VibrationStarted()]);
        expect(find.text(_s.vibrateAgain), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('microphone', () {
    late FakeSignals signals;
    setUp(() => signals = FakeSignals());

    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.microphone,
      dark: dark,
      providers: [
        BlocProvider<MicrophoneBloc>(
          create: (_) => MicrophoneBloc(
            gateOf(signals, TestPermission.microphone),
            RecordAudio(hw),
            PlayRecording(hw),
            DiscardRecording(hw),
          )..add(const MicrophoneStarted()),
        ),
      ],
      page: (calls) => MicrophonePageHost(calls),
    );

    for (final dark in [false, true]) {
      testWidgets('renders idle (${dark ? 'dark' : 'light'})', (tester) async {
        await pump(tester, dark: dark);
        await _tick(tester);
        expect(find.text(_s.micIdle), findsOneWidget);
        expect(find.text(_s.micRecord), findsOneWidget);
        expect(find.text(_s.retry), findsOneWidget);
        expect(find.text(_s.failed), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a voice is recorded, played, then confirmed', (tester) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      await _tap(tester, find.byKey(MicrophoneTestPage.recordKey));
      await _tick(tester);
      await _tick(tester);
      hw.recordController.add(
        const RecordingLevel(level: .6, elapsed: Duration.zero),
      );
      await _tick(tester);
      expect(find.textContaining('Nível 60 %'), findsOneWidget);
      await tester.runAsync(hw.recordController.close);
      await _tick(tester);
      await _tick(tester);
      await _tick(tester);
      expect(find.text(_s.micDone), findsOneWidget);
      expect(find.text(_s.question(DeviceTest.microphone)), findsOneWidget);
      await _tap(tester, find.text(_s.passed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.microphone]?.result, TestResult.passed);
    });

    testWidgets('silence fails the test by itself', (tester) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      await _tap(tester, find.byKey(MicrophoneTestPage.recordKey));
      await _tick(tester);
      await _tick(tester);
      hw.recordController.add(
        const RecordingLevel(level: .01, elapsed: Duration.zero),
      );
      await tester.runAsync(hw.recordController.close);
      await _tick(tester);
      await _tick(tester);
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.microphone]?.result, TestResult.failed);
    });

    testWidgets('a refused permission asks with the app dialog first', (
      tester,
    ) async {
      signals.current = TestAccess.denied;
      await pump(tester);
      await _tick(tester);
      expect(find.text(_s.micDeniedTitle), findsOneWidget);
      expect(find.text(_s.micAllow), findsOneWidget);
      await _tap(tester, find.byKey(MicrophoneTestPage.recordKey));
      await tester.pumpAndSettle();
      // The dialog's title and the button share the words.
      expect(find.text(_s.micPermissionTitle), findsNWidgets(2));
      await tester.tap(find.text(_s.micPermissionNotNow));
      await tester.pumpAndSettle();
      expect(find.text(_s.micDeniedTitle), findsOneWidget);
    });

    testWidgets('a blocked permission opens the settings', (tester) async {
      signals.current = TestAccess.blocked;
      await pump(tester);
      await _tick(tester);
      await _tap(tester, find.byKey(MicrophoneTestPage.recordKey));
      await _tick(tester);
      expect(signals.settingsOpened, 1);
    });
  });

  group('light', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.lightSensor,
      dark: dark,
      providers: [
        BlocProvider<LightBloc>(
          create: (_) => LightBloc(uc.sensors)..add(const SensorTestStarted()),
        ),
      ],
      page: (calls) =>
          LightTestPage(onLeave: calls.left.add, onClose: () => calls.closed++),
    );

    for (final dark in [false, true]) {
      testWidgets(
        'covering then lighting passes (${dark ? 'dark' : 'light'})',
        (tester) async {
          final (results, _) = await pump(tester, dark: dark);
          await _tick(tester);
          hw.sensorsController.add(const SensorSample(lux: 312));
          await _tick(tester);
          expect(find.text('312'), findsOneWidget);
          expect(find.text(_s.lightCover), findsOneWidget);
          expect(find.text(_s.lightDark), findsOneWidget);
          hw.sensorsController.add(const SensorSample(lux: 1));
          await _tick(tester);
          expect(find.text(_s.lightUncover), findsOneWidget);
          hw.sensorsController.add(const SensorSample(lux: 500));
          await _tick(tester);
          await tester.pumpAndSettle();
          expect(
            results.runs[DeviceTest.lightSensor]?.result,
            TestResult.passed,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('"Falhou" fails it and "Repetir" listens again', (
      tester,
    ) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.lightSensor]?.result, TestResult.failed);
      await _tap(tester, find.text(_s.retry));
      await _tick(tester);
      expect(find.byType(TestResultView), findsNothing);
    });
  });

  group('proximity', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.proximity,
      dark: dark,
      providers: [
        BlocProvider<ProximityBloc>(
          create: (_) =>
              ProximityBloc(uc.sensors, ReadProximityRange(hw))
                ..add(const SensorTestStarted()),
        ),
      ],
      page: (calls) => ProximityTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('near then far passes (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        final (results, _) = await pump(tester, dark: dark);
        await _tick(tester);
        await _tick(tester);
        expect(find.text(_s.proximityCover), findsOneWidget);
        hw.sensorsController.add(const SensorSample(proximityCm: 0));
        await _tick(tester);
        expect(find.text(_s.proximityMoveAway), findsOneWidget);
        hw.sensorsController.add(const SensorSample(proximityCm: 5));
        await _tick(tester);
        await tester.pumpAndSettle();
        expect(results.runs[DeviceTest.proximity]?.result, TestResult.passed);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        '"Skip test" under the actions skips (${dark ? 'dark' : 'light'})',
        (tester) async {
          final (results, _) = await pump(tester, dark: dark);
          await _tick(tester);
          expect(find.text(_s.skipTest), findsOneWidget);
          await _tap(tester, find.text(_s.skipTest));
          await _tick(tester);
          expect(
            results.runs[DeviceTest.proximity]?.result,
            TestResult.skipped,
          );
        },
      );
    }
  });

  group('accelerometer', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.accelerometer,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<AccelerometerBloc>(
          create: (_) =>
              AccelerometerBloc(uc.sensors)..add(const SensorTestStarted()),
        ),
      ],
      page: (calls) => AccelerometerTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets(
        'shows the axes and passes once all moved (${dark ? 'dark' : 'light'})',
        (tester) async {
          final (results, _) = await pump(tester, dark: dark);
          await _tick(tester);
          hw.sensorsController.add(
            const SensorSample(acceleration: [0.1, 9.8, 0.2]),
          );
          await _tick(tester);
          expect(find.text(_s.axesTitle.toUpperCase()), findsOneWidget);
          expect(find.text(_s.accelValue(9.8)), findsOneWidget);
          expect(find.text(_s.accelTilt), findsOneWidget);
          hw.sensorsController.add(const SensorSample(acceleration: [7, 0, 9]));
          await _tick(tester);
          await tester.pumpAndSettle();
          expect(
            results.runs[DeviceTest.accelerometer]?.result,
            TestResult.passed,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('charging', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.charging,
      dark: dark,
      providers: [
        BlocProvider<ChargingBloc>(
          create: (_) => ChargingBloc(
            ReadCharging(hw),
            interval: const Duration(milliseconds: 5),
          )..add(const ChargingStarted()),
        ),
      ],
      page: (calls) => ChargingTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('plug then unplug passes (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        hw.chargingNow = const ChargingReading(
          plugged: true,
          currentUa: 1800000,
          voltageMv: 9000,
          levelPercent: 82,
        );
        final (results, _) = await pump(tester, dark: dark);
        await _tick(tester);
        await tester.pump(const Duration(milliseconds: 10));
        expect(find.text(_s.chargingUnplug), findsOneWidget);
        expect(find.text(_s.chargingNow), findsOneWidget);
        expect(find.text('1,8 A · 9 V · 82 %'), findsOneWidget);
        hw.chargingNow = const ChargingReading(plugged: false);
        await tester.pump(const Duration(milliseconds: 10));
        await tester.pump();
        await tester.pumpAndSettle();
        expect(results.runs[DeviceTest.charging]?.result, TestResult.passed);
        // Let the polling loop see the page gone.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 10));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('bluetooth', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.bluetooth,
      dark: dark,
      providers: [
        BlocProvider<BluetoothBloc>(
          create: (_) => BluetoothBloc(
            ReadBluetooth(hw),
            uc.run,
            interval: const Duration(milliseconds: 5),
          )..add(const BluetoothStarted()),
        ),
      ],
      page: (calls) => BluetoothTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    testWidgets('an adapter that is on passes', (tester) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      await _tick(tester);
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.bluetooth]?.result, TestResult.passed);
    });

    for (final dark in [false, true]) {
      testWidgets(
        'an adapter that is off offers to enable it (${dark ? 'dark' : 'light'})',
        (tester) async {
          hw.bluetooth = false;
          await pump(tester, dark: dark);
          await _tick(tester);
          await tester.pump(const Duration(milliseconds: 10));
          expect(find.text(_s.bluetoothOff), findsOneWidget);
          expect(find.text(_s.bluetoothOffBody), findsOneWidget);
          await _tap(tester, find.byKey(BluetoothTestPage.enableKey));
          await _tick(tester);
          expect(hw.commands, [const BluetoothSettingsOpened()]);
          expect(tester.takeException(), isNull);
          // Turn it on so the polling loop ends with the test.
          hw.bluetooth = true;
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
        },
      );
    }
  });

  group('fingerprint', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.fingerprint,
      dark: dark,
      providers: [
        BlocProvider<FingerprintBloc>(
          create: (_) => FingerprintBloc(AuthenticateFingerprint(hw)),
        ),
      ],
      page: (calls) => FingerprintTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets('a recognized finger passes (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        final (results, _) = await pump(tester, dark: dark);
        expect(find.text(_s.fingerprintIdle), findsOneWidget);
        await _tap(tester, find.byKey(FingerprintTestPage.scanKey));
        await _tick(tester);
        await tester.pumpAndSettle();
        expect(hw.prompt?.title, _s.fingerprintPromptTitle);
        expect(results.runs[DeviceTest.fingerprint]?.result, TestResult.passed);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a rejected finger offers to try again', (tester) async {
      hw.outcome = BiometricOutcome.failed;
      await pump(tester);
      await _tap(tester, find.byKey(FingerprintTestPage.scanKey));
      await _tick(tester);
      expect(find.text(_s.fingerprintRejected), findsOneWidget);
      expect(find.text(_s.fingerprintRetry), findsOneWidget);
    });

    testWidgets('no enrolled finger says so', (tester) async {
      hw.outcome = BiometricOutcome.noneEnrolled;
      await pump(tester);
      await _tap(tester, find.byKey(FingerprintTestPage.scanKey));
      await _tick(tester);
      expect(find.text(_s.fingerprintNoneEnrolled), findsOneWidget);
    });
  });

  group('volume keys', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.volumeUp,
      tests: const [DeviceTest.volumeUp, DeviceTest.volumeDown],
      dark: dark,
      providers: [
        BlocProvider<VolumeKeysBloc>(
          create: (_) =>
              VolumeKeysBloc(WatchVolumeKeys(hw))
                ..add(const VolumeKeysListened()),
        ),
      ],
      page: (calls) => VolumeTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    for (final dark in [false, true]) {
      testWidgets(
        'each key is marked and both pass (${dark ? 'dark' : 'light'})',
        (tester) async {
          final (results, _) = await pump(tester, dark: dark);
          await _tick(tester);
          expect(find.text(_s.volumeTitle), findsOneWidget);
          hw.keysController.add(VolumeKey.up);
          await _tick(tester);
          expect(find.text(_s.volumeDetected), findsOneWidget);
          expect(results.runs[DeviceTest.volumeUp]?.result, TestResult.passed);
          expect(results.runs.containsKey(DeviceTest.volumeDown), isFalse);
          hw.keysController.add(VolumeKey.down);
          await _tick(tester);
          await tester.pumpAndSettle();
          expect(
            results.runs[DeviceTest.volumeDown]?.result,
            TestResult.passed,
          );
          expect(find.byType(TestResultView), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('"Falhou" fails both keys', (tester) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.volumeUp]?.result, TestResult.failed);
      expect(results.runs[DeviceTest.volumeDown]?.result, TestResult.failed);
    });
  });
}

/// The microphone page with the callbacks of [calls].
class MicrophonePageHost extends StatelessWidget {
  const MicrophonePageHost(this.calls, {super.key});

  final TestPageCalls calls;

  @override
  Widget build(BuildContext context) => MicrophoneTestPage(
    onLeave: calls.left.add,
    onClose: () => calls.closed++,
  );
}

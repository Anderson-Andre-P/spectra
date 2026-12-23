import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/application/bluetooth_bloc.dart';
import 'package:spectra/features/device_tests/application/bluetooth_scan_bloc.dart';
import 'package:spectra/features/device_tests/application/charging_bloc.dart';
import 'package:spectra/features/device_tests/application/display_test_bloc.dart';
import 'package:spectra/features/device_tests/application/fingerprint_bloc.dart';
import 'package:spectra/features/device_tests/application/microphone_bloc.dart';
import 'package:spectra/features/device_tests/application/multitouch_bloc.dart';
import 'package:spectra/features/device_tests/application/sensor_blocs.dart';
import 'package:spectra/features/device_tests/application/tone_bloc.dart';
import 'package:spectra/features/device_tests/application/torch_bloc.dart';
import 'package:spectra/features/device_tests/application/vibration_bloc.dart';
import 'package:spectra/features/device_tests/application/volume_keys_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/usecases/authenticate_fingerprint.dart';
import 'package:spectra/features/device_tests/domain/usecases/play_recording.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_bluetooth.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_signals.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_charging.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/record_audio.dart';
import 'package:spectra/features/device_tests/domain/usecases/run_output.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_headphones.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_sensors.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_volume_keys.dart';
import 'package:spectra/features/device_tests/presentation/pages/accelerometer_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/bluetooth_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/charging_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/display_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/fingerprint_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/flashlight_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/light_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/microphone_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/multitouch_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/proximity_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_actions.dart';
import 'package:spectra/features/device_tests/presentation/pages/tone_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/vibration_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/volume_test_page.dart';

import '../../application/hardware_fakes.dart';
import '../../application/signal_fakes.dart';
import 'test_page_harness.dart';

/// The pages every test screen of this pass is checked on: no overflow at
/// text scale 1.3, and every tap target at least 48 dp with a label.
void main() {
  late FakeHardware hw;
  late RunOutput run;
  late WatchTestSensors sensors;
  late FakeSignals signals;
  setUp(() {
    hw = FakeHardware();
    run = RunOutput(hw);
    sensors = WatchTestSensors(hw);
    signals = FakeSignals();
  });

  final pages = <String, Future<void> Function(WidgetTester, bool)>{};

  Future<void> pump(
    WidgetTester t,
    bool dark,
    DeviceTest test,
    List<BlocProvider> providers,
    Widget Function(TestPageCalls) page, {
    List<DeviceTest>? tests,
  }) => pumpTestPage(
    t,
    test: test,
    tests: tests,
    dark: dark,
    textScale: 1.3,
    providers: providers,
    page: page,
  );

  pages['display'] = (t, d) => pump(t, d, DeviceTest.display, [
    BlocProvider<DisplayTestBloc>(create: (_) => DisplayTestBloc()),
  ], (c) => DisplayTestPage(onLeave: c.left.add, onClose: () {}));
  pages['multitouch'] = (t, d) => pump(t, d, DeviceTest.multitouch, [
    BlocProvider<MultitouchBloc>(
      create: (_) => MultitouchBloc(
        ReadTestsOverview(
          FakeTestResults(),
          FakeTestCapabilities(const TestCapabilities(maxTouchPoints: 10)),
        ),
      )..add(const MultitouchStarted()),
    ),
  ], (c) => MultitouchTestPage(onLeave: c.left.add, onClose: () {}));
  pages['flashlight'] = (t, d) => pump(t, d, DeviceTest.flashlight, [
    BlocProvider<TorchBloc>(create: (_) => TorchBloc(run)),
  ], (c) => FlashlightTestPage(onLeave: c.left.add, onClose: () {}));
  for (final test in [DeviceTest.loudspeaker, DeviceTest.earpiece]) {
    pages[test.name] = (t, d) => pump(t, d, test, [
      BlocProvider<ToneBloc>(
        create: (_) => ToneBloc(
          test == DeviceTest.earpiece
              ? ToneOutput.earpiece
              : ToneOutput.speaker,
          run,
          WatchHeadphones(hw),
        )..add(const ToneWatchStarted()),
      ),
    ], (c) => ToneTestPage(test: test, onLeave: c.left.add, onClose: () {}));
  }
  pages['vibration'] = (t, d) => pump(t, d, DeviceTest.vibration, [
    BlocProvider<VibrationBloc>(
      create: (_) => VibrationBloc(run, patternLength: Duration.zero),
    ),
  ], (c) => VibrationTestPage(onLeave: c.left.add, onClose: () {}));
  pages['microphone'] = (t, d) => pump(t, d, DeviceTest.microphone, [
    BlocProvider<MicrophoneBloc>(
      create: (_) => MicrophoneBloc(
        gateOf(signals, TestPermission.microphone),
        RecordAudio(hw),
        PlayRecording(hw),
        DiscardRecording(hw),
      )..add(const MicrophoneStarted()),
    ),
  ], (c) => MicrophoneTestPage(onLeave: c.left.add, onClose: () {}));
  pages['light'] = (t, d) => pump(t, d, DeviceTest.lightSensor, [
    BlocProvider<LightBloc>(
      create: (_) => LightBloc(sensors)..add(const SensorTestStarted()),
    ),
  ], (c) => LightTestPage(onLeave: c.left.add, onClose: () {}));
  pages['proximity'] = (t, d) => pump(t, d, DeviceTest.proximity, [
    BlocProvider<ProximityBloc>(
      create: (_) =>
          ProximityBloc(sensors, ReadProximityRange(hw))
            ..add(const SensorTestStarted()),
    ),
  ], (c) => ProximityTestPage(onLeave: c.left.add, onClose: () {}));
  pages['accelerometer'] = (t, d) => pump(t, d, DeviceTest.accelerometer, [
    BlocProvider<AccelerometerBloc>(
      create: (_) => AccelerometerBloc(sensors)..add(const SensorTestStarted()),
    ),
  ], (c) => AccelerometerTestPage(onLeave: c.left.add, onClose: () {}));
  pages['charging'] = (t, d) => pump(t, d, DeviceTest.charging, [
    BlocProvider<ChargingBloc>(
      create: (_) => ChargingBloc(
        ReadCharging(hw),
        interval: const Duration(milliseconds: 5),
      )..add(const ChargingStarted()),
    ),
  ], (c) => ChargingTestPage(onLeave: c.left.add, onClose: () {}));
  pages['bluetooth'] = (t, d) => pump(t, d, DeviceTest.bluetooth, [
    BlocProvider<BluetoothBloc>(
      create: (_) => BluetoothBloc(
        ReadBluetooth(hw),
        run,
        interval: const Duration(milliseconds: 5),
      )..add(const BluetoothStarted()),
    ),
    BlocProvider<BluetoothScanBloc>(
      create: (_) => BluetoothScanBloc(
        gateOf(signals, TestPermission.nearbyDevices),
        WatchBluetoothScan(signals),
      )..add(const BluetoothScanStarted()),
    ),
  ], (c) => BluetoothTestPage(onLeave: c.left.add, onClose: () {}));
  pages['fingerprint'] = (t, d) => pump(t, d, DeviceTest.fingerprint, [
    BlocProvider<FingerprintBloc>(
      create: (_) => FingerprintBloc(AuthenticateFingerprint(hw)),
    ),
  ], (c) => FingerprintTestPage(onLeave: c.left.add, onClose: () {}));
  pages['volume'] = (t, d) => pump(
    t,
    d,
    DeviceTest.volumeUp,
    [
      BlocProvider<VolumeKeysBloc>(
        create: (_) =>
            VolumeKeysBloc(WatchVolumeKeys(hw))
              ..add(const VolumeKeysListened()),
      ),
    ],
    (c) => VolumeTestPage(onLeave: c.left.add, onClose: () {}),
    tests: const [DeviceTest.volumeUp, DeviceTest.volumeDown],
  );

  for (final dark in [false, true]) {
    for (final name in [
      'display',
      'multitouch',
      'flashlight',
      'loudspeaker',
      'earpiece',
      'vibration',
      'microphone',
      'light',
      'proximity',
      'accelerometer',
      'charging',
      'bluetooth',
      'fingerprint',
      'volume',
    ]) {
      testWidgets('$name at text scale 1.3 fits and is reachable '
          '(${dark ? 'dark' : 'light'})', (t) async {
        final handle = t.ensureSemantics();
        await pages[name]!(t, dark);
        await t.pump(const Duration(milliseconds: 50));
        expect(t.takeException(), isNull);
        // The auto-detect tests carry the design's outlined skip button.
        expect(
          find.byKey(TestSkipButton.buttonKey),
          const ['light', 'proximity', 'charging', 'volume'].contains(name)
              ? findsOneWidget
              : findsNothing,
        );
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(milliseconds: 20));
      });
    }
  }
}

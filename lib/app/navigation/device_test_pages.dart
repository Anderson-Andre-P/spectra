import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../features/device_tests/application/bluetooth_bloc.dart';
import '../../features/device_tests/application/bluetooth_scan_bloc.dart';
import '../../features/device_tests/application/camera_test_bloc.dart';
import '../../features/device_tests/application/charging_bloc.dart';
import '../../features/device_tests/application/compass_bloc.dart';
import '../../features/device_tests/application/display_test_bloc.dart';
import '../../features/device_tests/application/fingerprint_bloc.dart';
import '../../features/device_tests/application/gps_bloc.dart';
import '../../features/device_tests/application/gyroscope_bloc.dart';
import '../../features/device_tests/application/haptics_bloc.dart';
import '../../features/device_tests/application/microphone_bloc.dart';
import '../../features/device_tests/application/multitouch_bloc.dart';
import '../../features/device_tests/application/orientation_bloc.dart';
import '../../features/device_tests/application/power_button_bloc.dart';
import '../../features/device_tests/application/sensor_blocs.dart';
import '../../features/device_tests/application/signal_access.dart';
import '../../features/device_tests/application/sim_signal_bloc.dart';
import '../../features/device_tests/application/test_session_bloc.dart';
import '../../features/device_tests/application/tone_bloc.dart';
import '../../features/device_tests/application/torch_bloc.dart';
import '../../features/device_tests/application/touch_grid_bloc.dart';
import '../../features/device_tests/application/vibration_bloc.dart';
import '../../features/device_tests/application/volume_keys_bloc.dart';
import '../../features/device_tests/application/wifi_scan_bloc.dart';
import '../../features/device_tests/domain/entities/action_outcomes.dart';
import '../../features/device_tests/domain/entities/device_test.dart';
import '../../features/device_tests/domain/entities/hardware_readings.dart';
import '../../features/device_tests/domain/entities/test_access.dart';
import '../../features/device_tests/presentation/pages/accelerometer_test_page.dart';
import '../../features/device_tests/presentation/pages/bluetooth_test_page.dart';
import '../../features/device_tests/presentation/pages/camera_test_page.dart';
import '../../features/device_tests/presentation/pages/charging_test_page.dart';
import '../../features/device_tests/presentation/pages/compass_test_page.dart';
import '../../features/device_tests/presentation/pages/display_test_page.dart';
import '../../features/device_tests/presentation/pages/fingerprint_test_page.dart';
import '../../features/device_tests/presentation/pages/flashlight_test_page.dart';
import '../../features/device_tests/presentation/pages/gps_test_page.dart';
import '../../features/device_tests/presentation/pages/gyroscope_test_page.dart';
import '../../features/device_tests/presentation/pages/haptics_test_page.dart';
import '../../features/device_tests/presentation/pages/light_test_page.dart';
import '../../features/device_tests/presentation/pages/microphone_test_page.dart';
import '../../features/device_tests/presentation/pages/multitouch_test_page.dart';
import '../../features/device_tests/presentation/pages/power_button_test_page.dart';
import '../../features/device_tests/presentation/pages/proximity_test_page.dart';
import '../../features/device_tests/presentation/pages/rotation_test_page.dart';
import '../../features/device_tests/presentation/pages/sim_test_page.dart';
import '../../features/device_tests/presentation/pages/tone_test_page.dart';
import '../../features/device_tests/presentation/pages/touchscreen_test_page.dart';
import '../../features/device_tests/presentation/pages/vibration_test_page.dart';
import '../../features/device_tests/presentation/pages/volume_test_page.dart';
import '../../features/device_tests/presentation/pages/wifi_test_page.dart';
import 'app_routes.dart';

/// The screen of each device test, built for [AppRoutes.deviceTestPattern].
/// Each entry provides the blocs its page reads (its `TestSessionBloc`
/// included) and leaves through [leaveTest] and [closeTest]. A test missing
/// here is never opened: the route sends it to the list, like an
/// unavailable one.
final Map<DeviceTest, Widget Function(BuildContext context, DeviceTest test)>
deviceTestPages = {
  DeviceTest.display: (context, test) => _session(
    test,
    BlocProvider<DisplayTestBloc>(create: (_) => DisplayTestBloc()),
    (context) => DisplayTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.touchscreen: (context, test) => _session(
    test,
    BlocProvider<TouchGridBloc>(create: (_) => TouchGridBloc()),
    (context) => TouchscreenTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.multitouch: (context, test) => _session(
    test,
    // Reads the touches the phone reports from the tests overview: the
    // shell's list bloc is not above a test screen.
    BlocProvider<MultitouchBloc>(
      create: (_) => MultitouchBloc(sl())..add(const MultitouchStarted()),
    ),
    (context) => MultitouchTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.flashlight: (context, test) => _session(
    test,
    BlocProvider<TorchBloc>(create: (_) => TorchBloc(sl())),
    (context) => FlashlightTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.loudspeaker: (context, test) => _tone(test),
  DeviceTest.earpiece: (context, test) => _tone(test),
  DeviceTest.vibration: (context, test) => _session(
    test,
    BlocProvider<VibrationBloc>(create: (_) => VibrationBloc(sl())),
    (context) => VibrationTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.microphone: (context, test) => _session(
    test,
    BlocProvider<MicrophoneBloc>(
      create: (_) => MicrophoneBloc(
        SignalAccessGate(TestPermission.microphone, sl(), sl(), sl()),
        sl(),
        sl(),
        sl(),
      )..add(const MicrophoneStarted()),
    ),
    (context) => MicrophoneTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.lightSensor: (context, test) => _session(
    test,
    BlocProvider<LightBloc>(
      create: (_) => LightBloc(sl())..add(const SensorTestStarted()),
    ),
    (context) => LightTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.proximity: (context, test) => _session(
    test,
    BlocProvider<ProximityBloc>(
      create: (_) => ProximityBloc(sl(), sl())..add(const SensorTestStarted()),
    ),
    (context) => ProximityTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.accelerometer: (context, test) => _session(
    test,
    BlocProvider<AccelerometerBloc>(
      create: (_) => AccelerometerBloc(sl())..add(const SensorTestStarted()),
    ),
    (context) => AccelerometerTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.charging: (context, test) => _session(
    test,
    BlocProvider<ChargingBloc>(
      create: (_) => ChargingBloc(sl())..add(const ChargingStarted()),
    ),
    (context) => ChargingTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.bluetooth: (context, test) => _session(
    test,
    BlocProvider<BluetoothBloc>(
      create: (_) => BluetoothBloc(sl(), sl())..add(const BluetoothStarted()),
    ),
    // The scan: needs the nearby-devices permission, asked by the page.
    others: [
      BlocProvider<BluetoothScanBloc>(
        create: (_) =>
            sl<BluetoothScanBloc>()..add(const BluetoothScanStarted()),
      ),
    ],
    (context) => BluetoothTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.fingerprint: (context, test) => _session(
    test,
    BlocProvider<FingerprintBloc>(create: (_) => FingerprintBloc(sl())),
    (context) => FingerprintTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  // Radios, motion, cameras and haptics: each bloc comes from the DI, which
  // gives the permission gates their usecases.
  DeviceTest.wifi: (context, test) => _session(
    test,
    BlocProvider<WifiScanBloc>(
      create: (_) => sl<WifiScanBloc>()..add(const WifiScanStarted()),
    ),
    (context) => WifiTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.gps: (context, test) => _session(
    test,
    BlocProvider<GpsBloc>(
      create: (_) => sl<GpsBloc>()..add(const GpsStarted()),
    ),
    (context) => GpsTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.sim: (context, test) => _session(
    test,
    BlocProvider<SimSignalBloc>(
      create: (_) => sl<SimSignalBloc>()..add(const SimSignalStarted()),
    ),
    (context) => SimTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.compass: (context, test) => _session(
    test,
    BlocProvider<CompassBloc>(
      create: (_) => sl<CompassBloc>()..add(const CompassStarted()),
    ),
    (context) => CompassTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.gyroscope: (context, test) => _session(
    test,
    BlocProvider<GyroscopeBloc>(
      create: (_) => sl<GyroscopeBloc>()..add(const GyroscopeStarted()),
    ),
    (context) => GyroscopeTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.rotation: (context, test) => _session(
    test,
    BlocProvider<OrientationBloc>(
      create: (_) => sl<OrientationBloc>()..add(const OrientationStarted()),
    ),
    (context) => RotationTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.powerButton: (context, test) => _session(
    test,
    BlocProvider<PowerButtonBloc>(
      create: (_) => sl<PowerButtonBloc>()..add(const PowerButtonStarted()),
    ),
    (context) => PowerButtonTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.rearCamera: (context, test) => _session(
    test,
    BlocProvider<CameraTestBloc>(
      create: (_) => sl<CameraTestBloc>(param1: CameraFacing.rear),
    ),
    (context) => CameraTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.frontCamera: (context, test) => _session(
    test,
    BlocProvider<CameraTestBloc>(
      create: (_) => sl<CameraTestBloc>(param1: CameraFacing.front),
    ),
    (context) => CameraTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  DeviceTest.haptics: (context, test) => _session(
    test,
    BlocProvider<HapticsBloc>(create: (_) => sl<HapticsBloc>()),
    (context) => HapticsTestPage(
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
    ),
  ),
  // Volume + and − share one screen, and one session for both.
  DeviceTest.volumeUp: (context, test) => _volume(),
  DeviceTest.volumeDown: (context, test) => _volume(),
};

/// [test]'s session and the test's own bloc ([provider]) above its page.
Widget _session(
  DeviceTest test,
  BlocProvider provider,
  Widget Function(BuildContext context) page, {
  List<DeviceTest>? tests,
  List<BlocProvider> others = const [],
}) => MultiBlocProvider(
  providers: [
    BlocProvider<TestSessionBloc>(
      create: (_) =>
          sl<TestSessionBloc>(param1: tests ?? [test])
            ..add(const TestSessionStarted()),
    ),
    provider,
    ...others,
  ],
  child: Builder(builder: page),
);

/// The loudspeaker or call-speaker screen: the tone plays on [test]'s
/// output and the headphones are watched from the start.
Widget _tone(DeviceTest test) => _session(
  test,
  BlocProvider<ToneBloc>(
    create: (_) => ToneBloc(
      test == DeviceTest.earpiece ? ToneOutput.earpiece : ToneOutput.speaker,
      sl(),
      sl(),
    )..add(const ToneWatchStarted()),
  ),
  (context) => ToneTestPage(
    test: test,
    onLeave: (next) => leaveTest(context, next),
    onClose: () => closeTest(context),
  ),
);

/// The volume keys screen, one session for volume + and −.
Widget _volume() => _session(
  DeviceTest.volumeUp,
  BlocProvider<VolumeKeysBloc>(
    create: (_) => VolumeKeysBloc(sl())..add(const VolumeKeysListened()),
  ),
  (context) => VolumeTestPage(
    onLeave: (next) => leaveTest(context, next),
    onClose: () => closeTest(context),
  ),
  tests: const [DeviceTest.volumeUp, DeviceTest.volumeDown],
);

/// Opens [test] over the list. The list offers available tests only; a
/// test without a screen is not pushed, since a refused push would stack a
/// second list.
void openTest(BuildContext context, DeviceTest test) {
  if (!deviceTestPages.containsKey(test)) return;
  context.push(AppRoutes.deviceTest(test.slug));
}

/// Leaves a test after "Pular", "Próximo teste" or "Concluir": [next] (an
/// available test, see `TestsOverview.nextAvailable`) replaces the screen,
/// so back still returns to the list. Without a next test, or when it has
/// no screen yet, it goes back to the list.
void leaveTest(BuildContext context, DeviceTest? next) {
  if (next == null || !deviceTestPages.containsKey(next)) {
    closeTest(context);
  } else {
    context.pushReplacement(AppRoutes.deviceTest(next.slug));
  }
}

/// Back to the list without saving (close button, Android back). A test
/// opened from a link has no list below it, so the list is opened instead.
void closeTest(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.system);
  }
}

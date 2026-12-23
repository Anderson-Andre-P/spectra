import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/core/di/injection_container.dart';
import 'package:spectra/features/device_tests/application/camera_test_bloc.dart';
import 'package:spectra/features/device_tests/application/compass_bloc.dart';
import 'package:spectra/features/device_tests/application/gps_bloc.dart';
import 'package:spectra/features/device_tests/application/gyroscope_bloc.dart';
import 'package:spectra/features/device_tests/application/haptics_bloc.dart';
import 'package:spectra/features/device_tests/application/orientation_bloc.dart';
import 'package:spectra/features/device_tests/application/power_button_bloc.dart';
import 'package:spectra/features/device_tests/application/sim_signal_bloc.dart';
import 'package:spectra/features/device_tests/application/test_session_bloc.dart';
import 'package:spectra/features/device_tests/application/tests_list_bloc.dart';
import 'package:spectra/features/device_tests/application/wifi_scan_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/action_outcomes.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';

void main() {
  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    setupDependencies(await SharedPreferences.getInstance());
  });
  tearDown(() => sl.reset());

  test('builds a new session bloc for each screen', () async {
    final a = sl<TestSessionBloc>(param1: [DeviceTest.display]);
    final b = sl<TestSessionBloc>(
      param1: [DeviceTest.volumeUp, DeviceTest.volumeDown],
    );
    expect(a, isNot(same(b)));
    expect(a.state.phase, TestPhase.running);
    await (a.close(), b.close()).wait;
  });

  test('builds a new tests list bloc for each place that shows it', () async {
    final list = sl<TestsListBloc>();
    final shortcut = sl<TestsListBloc>();
    expect(list, isNot(same(shortcut)));
    expect(list.state.status, TestsListStatus.loading);
    await (list.close(), shortcut.close()).wait;
  });

  test('builds the blocs of the radio, motion and action tests', () async {
    final blocs = <Bloc<Object?, Object?>>[
      sl<WifiScanBloc>(),
      sl<GpsBloc>(),
      sl<SimSignalBloc>(),
      sl<CompassBloc>(),
      sl<GyroscopeBloc>(),
      sl<OrientationBloc>(),
      sl<PowerButtonBloc>(),
      sl<HapticsBloc>(),
      sl<CameraTestBloc>(param1: CameraFacing.front),
    ];
    expect(
      sl<CameraTestBloc>(param1: CameraFacing.rear).facing,
      CameraFacing.rear,
    );
    expect(sl<WifiScanBloc>(), isNot(same(blocs.first)));
    for (final b in blocs) {
      await b.close();
    }
  });
}

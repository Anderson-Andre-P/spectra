import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/core/di/injection_container.dart';
import 'package:spectra/features/device_tests/application/test_session_bloc.dart';
import 'package:spectra/features/device_tests/application/tests_list_bloc.dart';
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
}

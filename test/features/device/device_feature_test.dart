import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/device_feature.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';

void main() {
  test('the real registration resolves a PermissionBloc', () async {
    SharedPreferences.setMockInitialValues({});
    final sl = GetIt.asNewInstance()
      ..registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance(),
      );
    registerDeviceFeature(sl);

    final bloc = sl<PermissionBloc>();
    expect(bloc, isA<PermissionBloc>());
    await bloc.close();
  });

  test('the dashboard registration asks for notifications only', () async {
    SharedPreferences.setMockInitialValues({});
    final sl = GetIt.asNewInstance()
      ..registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance(),
      );
    registerDeviceFeature(sl);

    final bloc = sl<PermissionBloc>(instanceName: dashboardPermissions);
    expect(bloc.permissions, [AppPermission.notification]);
    await bloc.close();
  });

  test('the microphone registration asks for the microphone only', () async {
    SharedPreferences.setMockInitialValues({});
    final sl = GetIt.asNewInstance()
      ..registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance(),
      );
    registerDeviceFeature(sl);

    final bloc = sl<PermissionBloc>(instanceName: microphonePermissions);
    expect(bloc.permissions, [AppPermission.microphone]);
    await bloc.close();
  });

  test('the activity PermissionBloc reads only the activity', () async {
    SharedPreferences.setMockInitialValues({});
    final sl = GetIt.asNewInstance()
      ..registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance(),
      );
    registerDeviceFeature(sl);

    final bloc = sl<PermissionBloc>(instanceName: activityPermissions);
    expect(bloc.permissions, [AppPermission.activity]);
    await bloc.close();
  });
}

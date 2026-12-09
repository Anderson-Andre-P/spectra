import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/device_feature.dart';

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
}

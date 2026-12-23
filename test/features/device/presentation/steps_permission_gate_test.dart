import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/application/sensors_bloc.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:spectra/features/device/domain/entities/sensors_info.dart';
import 'package:spectra/features/device/domain/repositories/device_repository.dart';
import 'package:spectra/features/device/domain/usecases/open_permission_settings.dart';
import 'package:spectra/features/device/domain/usecases/watch_sensors.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/steps_permission_gate.dart';

import '../../../helpers/pump_app.dart';

const _pt = DeviceStringsPt();

class _Info implements UseCase<SensorsInfo, NoParams> {
  _Info(this.available);

  final List<String> available;

  @override
  Future<Result<SensorsInfo>> call(NoParams params) async =>
      Success(SensorsInfo(total: 1, available: available));
}

class _Repo implements DeviceRepository {
  int watches = 0;

  @override
  Stream<SensorReadings> watchSensors() {
    watches++;
    return const Stream<SensorReadings>.empty();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Check implements UseCase<PermissionStatus, AppPermission> {
  @override
  Future<Result<PermissionStatus>> call(AppPermission params) async =>
      const Success(PermissionStatus(state: PermissionState.denied));
}

class _Grant implements UseCase<PermissionStatus, AppPermission> {
  int calls = 0;

  @override
  Future<Result<PermissionStatus>> call(AppPermission params) async {
    calls++;
    return const Success(PermissionStatus(state: PermissionState.granted));
  }
}

class _Nothing<P> implements UseCase<void, P> {
  @override
  Future<Result<void>> call(P params) async => const Success<void>(null);
}

void main() {
  late _Repo repo;
  late _Grant grant;
  late int created;

  Future<void> pump(WidgetTester tester, bool dark, List<String> sensors) {
    repo = _Repo();
    grant = _Grant();
    created = 0;
    return pumpApp(
      tester,
      BlocProvider(
        create: (_) =>
            SensorsBloc(_Info(sensors), WatchSensors(repo))
              ..add(const SensorsStarted()),
        child: StepsPermissionGate(
          create: () {
            created++;
            return PermissionBloc(
              _Check(),
              grant,
              _Nothing<AppPermission>(),
              _Nothing<PermissionSettings>(),
              permissions: const [AppPermission.activity],
            )..add(const PermissionsTabShown());
          },
          child: const Text('sensors'),
        ),
      ),
      dark: dark,
    );
  }

  testBothThemes('asks for the activity when the phone has a step counter', (
    tester,
    dark,
  ) async {
    await pump(tester, dark, ['light', 'stepCounter']);
    await tester.pumpAndSettle();
    expect(find.text('sensors'), findsOneWidget);
    expect(find.text(_pt.activityNoticeTitle), findsOneWidget);
    expect(find.text(_pt.permissionAllow), findsOneWidget);
    expect(find.text(_pt.permissionNotNow), findsOneWidget);
  });

  testBothThemes('a grant restarts the sensors stream', (tester, dark) async {
    await pump(tester, dark, ['stepCounter']);
    await tester.pumpAndSettle();
    expect(repo.watches, 1);
    await tester.tap(find.text(_pt.permissionAllow));
    await tester.pumpAndSettle();
    expect(grant.calls, 1);
    expect(repo.watches, 2);
  });

  testBothThemes('a phone without a step counter is never asked', (
    tester,
    dark,
  ) async {
    await pump(tester, dark, ['light']);
    await tester.pumpAndSettle();
    expect(created, 0);
    expect(find.text(_pt.activityNoticeTitle), findsNothing);
  });
}

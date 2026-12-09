import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:spectra/features/device/domain/repositories/permission_repository.dart';
import 'package:spectra/features/device/domain/usecases/check_permission.dart';
import 'package:spectra/features/device/domain/usecases/decline_permission.dart';
import 'package:spectra/features/device/domain/usecases/open_permission_settings.dart';
import 'package:spectra/features/device/domain/usecases/request_permission.dart';

class _Repo implements PermissionRepository {
  _Repo({this.fail = false});

  final bool fail;
  final calls = <String>[];
  static const _s = PermissionStatus(state: PermissionState.granted);

  void _maybeFail() {
    if (fail) throw StateError('boom');
  }

  @override
  Future<PermissionStatus> status(AppPermission p) async {
    _maybeFail();
    calls.add('status');
    return _s;
  }

  @override
  Future<PermissionStatus> request(AppPermission p) async {
    _maybeFail();
    calls.add('request');
    return _s;
  }

  @override
  Future<void> decline(AppPermission p) async {
    _maybeFail();
    calls.add('decline');
  }

  @override
  Future<void> openAppSettings() async {
    _maybeFail();
    calls.add('app');
  }

  @override
  Future<void> openLocationSettings() async {
    _maybeFail();
    calls.add('location');
  }
}

void main() {
  test('usecases delegate to the repository', () async {
    final r = _Repo();
    expect(
      await CheckPermission(r)(AppPermission.phone),
      isA<Success<PermissionStatus>>(),
    );
    await RequestPermission(r)(AppPermission.phone);
    await DeclinePermission(r)(AppPermission.phone);
    await OpenPermissionSettings(r)(PermissionSettings.app);
    await OpenPermissionSettings(r)(PermissionSettings.location);
    expect(r.calls, ['status', 'request', 'decline', 'app', 'location']);
  });

  test('usecases wrap thrown errors in a ResultFailure', () async {
    final r = _Repo(fail: true);
    expect(
      await CheckPermission(r)(AppPermission.phone),
      isA<ResultFailure<PermissionStatus>>(),
    );
    expect(
      await RequestPermission(r)(AppPermission.phone),
      isA<ResultFailure<PermissionStatus>>(),
    );
    expect(
      await DeclinePermission(r)(AppPermission.phone),
      isA<ResultFailure<void>>(),
    );
    expect(
      await OpenPermissionSettings(r)(PermissionSettings.app),
      isA<ResultFailure<void>>(),
    );
  });
}

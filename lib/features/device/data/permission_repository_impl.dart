import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/platform/device_channel.dart';
import '../domain/entities/app_permission.dart';
import '../domain/repositories/permission_repository.dart';
import 'permission_gateway.dart';

final class PermissionRepositoryImpl implements PermissionRepository {
  PermissionRepositoryImpl(this._gateway, this._prefs, this._channel);

  final PermissionGateway _gateway;
  final SharedPreferences _prefs;
  final DeviceChannel _channel;

  static String _key(AppPermission p) => 'perm.declined.${p.name}';

  static PermissionState _state(ph.PermissionStatus s) => switch (s) {
    ph.PermissionStatus.granted ||
    ph.PermissionStatus.limited => PermissionState.granted,
    ph.PermissionStatus.permanentlyDenied ||
    ph.PermissionStatus.restricted => PermissionState.permanentlyDenied,
    ph.PermissionStatus.denied ||
    ph.PermissionStatus.provisional => PermissionState.denied,
  };

  Future<PermissionStatus> _build(
    AppPermission p,
    ph.PermissionStatus s,
  ) async {
    final serviceOn = p == AppPermission.location
        ? await _gateway.locationServiceOn()
        : true;
    return PermissionStatus(
      state: _state(s),
      serviceOn: serviceOn,
      declined: _prefs.getBool(_key(p)) ?? false,
    );
  }

  @override
  Future<PermissionStatus> status(AppPermission p) async =>
      _build(p, await _gateway.status(p));

  @override
  Future<PermissionStatus> request(AppPermission p) async {
    await _prefs.remove(_key(p));
    return _build(p, await _gateway.request(p));
  }

  @override
  Future<void> decline(AppPermission p) => _prefs.setBool(_key(p), true);

  @override
  Future<void> openAppSettings() => _gateway.openAppSettings();

  @override
  Future<void> openLocationSettings() => _channel.openLocationSettings();
}

import 'package:permission_handler/permission_handler.dart' as ph;

import '../domain/entities/app_permission.dart';

/// Thin wrapper over `permission_handler`, so the repository can be tested
/// without the plugin.
class PermissionGateway {
  const PermissionGateway();

  ph.Permission _of(AppPermission p) => switch (p) {
    AppPermission.location => ph.Permission.locationWhenInUse,
    AppPermission.phone => ph.Permission.phone,
    // Android below 13 has no runtime prompt: the plugin reports granted.
    AppPermission.notification => ph.Permission.notification,
    AppPermission.microphone => ph.Permission.microphone,
    // Below Android 10 the plugin reports granted.
    AppPermission.activity => ph.Permission.activityRecognition,
  };

  Future<ph.PermissionStatus> status(AppPermission p) => _of(p).status;

  Future<ph.PermissionStatus> request(AppPermission p) => _of(p).request();

  /// Whether the location services are on.
  Future<bool> locationServiceOn() async =>
      (await ph.Permission.locationWhenInUse.serviceStatus).isEnabled;

  Future<void> openAppSettings() => ph.openAppSettings();
}

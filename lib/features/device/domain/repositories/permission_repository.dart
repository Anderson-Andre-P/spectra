import '../entities/app_permission.dart';

/// Reads and asks for the permissions the app uses.
abstract interface class PermissionRepository {
  Future<PermissionStatus> status(AppPermission p);

  /// Shows the system prompt; clears the "declined" mark.
  Future<PermissionStatus> request(AppPermission p);

  /// Remembers that the user chose "not now" for [p].
  Future<void> decline(AppPermission p);

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}

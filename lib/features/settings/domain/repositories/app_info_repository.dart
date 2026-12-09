import '../entities/app_info.dart';

/// Where the app's own version comes from.
abstract interface class AppInfoRepository {
  /// Throws an `AppException` when the platform has no source for it.
  Future<AppInfo> read();
}

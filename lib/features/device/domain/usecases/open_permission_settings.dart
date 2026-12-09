import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/permission_repository.dart';

/// Which system settings screen to open.
enum PermissionSettings { app, location }

/// Opens a system settings screen. Never throws.
final class OpenPermissionSettings
    implements UseCase<void, PermissionSettings> {
  const OpenPermissionSettings(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Result<void>> call(PermissionSettings params) async {
    try {
      switch (params) {
        case PermissionSettings.app:
          await _repository.openAppSettings();
        case PermissionSettings.location:
          await _repository.openLocationSettings();
      }
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

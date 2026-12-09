import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_permission.dart';
import '../repositories/permission_repository.dart';

/// Shows the system prompt for a permission. Never throws.
final class RequestPermission
    implements UseCase<PermissionStatus, AppPermission> {
  const RequestPermission(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Result<PermissionStatus>> call(AppPermission params) async {
    try {
      return Success(await _repository.request(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

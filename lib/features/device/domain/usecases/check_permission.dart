import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_permission.dart';
import '../repositories/permission_repository.dart';

/// Reads where a permission stands. Never throws.
final class CheckPermission
    implements UseCase<PermissionStatus, AppPermission> {
  const CheckPermission(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Result<PermissionStatus>> call(AppPermission params) async {
    try {
      return Success(await _repository.status(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

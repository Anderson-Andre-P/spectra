import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_permission.dart';
import '../repositories/permission_repository.dart';

/// Remembers that the user chose "not now". Never throws.
final class DeclinePermission implements UseCase<void, AppPermission> {
  const DeclinePermission(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Result<void>> call(AppPermission params) async {
    try {
      await _repository.decline(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

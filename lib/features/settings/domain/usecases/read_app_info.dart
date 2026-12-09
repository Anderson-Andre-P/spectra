import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_info.dart';
import '../repositories/app_info_repository.dart';

/// Reads the app's version. Never throws.
final class ReadAppInfo implements UseCase<AppInfo, NoParams> {
  const ReadAppInfo(this._repository);

  final AppInfoRepository _repository;

  @override
  Future<Result<AppInfo>> call(NoParams params) async {
    try {
      return Success(await _repository.read());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

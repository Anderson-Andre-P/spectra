import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dashboard_period.dart';
import '../repositories/dashboard_prefs_repository.dart';

/// Reads the saved dashboard period. Never throws.
final class ReadDashboardPeriod implements UseCase<DashboardPeriod, NoParams> {
  const ReadDashboardPeriod(this._repository);

  final DashboardPrefsRepository _repository;

  @override
  Future<Result<DashboardPeriod>> call(NoParams params) async {
    try {
      return Success(_repository.readPeriod());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

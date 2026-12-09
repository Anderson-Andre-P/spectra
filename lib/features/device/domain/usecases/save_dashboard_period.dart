import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dashboard_period.dart';
import '../repositories/dashboard_prefs_repository.dart';

/// Saves the dashboard period. Never throws.
final class SaveDashboardPeriod implements UseCase<void, DashboardPeriod> {
  const SaveDashboardPeriod(this._repository);

  final DashboardPrefsRepository _repository;

  @override
  Future<Result<void>> call(DashboardPeriod params) async {
    try {
      await _repository.savePeriod(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

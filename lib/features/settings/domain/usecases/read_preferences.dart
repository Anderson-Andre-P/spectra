import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_preferences.dart';
import '../repositories/preferences_repository.dart';

/// Reads the saved choices. Never throws.
final class ReadPreferences implements UseCase<AppPreferences, NoParams> {
  const ReadPreferences(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<Result<AppPreferences>> call(NoParams params) async {
    try {
      return Success(_repository.read());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

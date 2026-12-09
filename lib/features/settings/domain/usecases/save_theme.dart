import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_preferences.dart';
import '../repositories/preferences_repository.dart';

/// Saves the theme choice. Never throws.
final class SaveTheme implements UseCase<void, ThemeChoice> {
  const SaveTheme(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<Result<void>> call(ThemeChoice params) async {
    try {
      await _repository.saveTheme(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

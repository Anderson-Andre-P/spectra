import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_preferences.dart';
import '../repositories/preferences_repository.dart';

/// Saves the language choice. Never throws.
final class SaveLanguage implements UseCase<void, LanguageChoice> {
  const SaveLanguage(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<Result<void>> call(LanguageChoice params) async {
    try {
      await _repository.saveLanguage(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

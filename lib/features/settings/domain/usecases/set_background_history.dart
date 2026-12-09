import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/background_history_repository.dart';

/// Turns the background history on or off. Never throws.
final class SetBackgroundHistory implements UseCase<bool, bool> {
  const SetBackgroundHistory(this._repository);

  final BackgroundHistoryRepository _repository;

  /// On success the value is the new state, [enabled].
  @override
  Future<Result<bool>> call(bool enabled) async {
    try {
      await _repository.setEnabled(enabled);
      return Success(enabled);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/test_hardware_repository.dart';

/// Plays the last recording, then discards it. Never throws.
final class PlayRecording implements UseCase<void, NoParams> {
  const PlayRecording(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) async {
    try {
      await _repository.playRecording();
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    } finally {
      try {
        await _repository.discardRecording();
      } on Object {
        // Nothing left to discard.
      }
    }
  }
}

/// Stops playback and drops the recording. Never throws.
final class DiscardRecording implements UseCase<void, NoParams> {
  const DiscardRecording(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) async {
    try {
      await _repository.discardRecording();
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

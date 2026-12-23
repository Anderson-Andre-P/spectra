import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/action_outcomes.dart';
import '../repositories/test_actions_repository.dart';

/// Opens the system camera facing [CameraFacing] and says how it ended.
/// Never throws.
final class CaptureCamera implements UseCase<CameraOutcome, CameraFacing> {
  const CaptureCamera(this._repository);

  final TestActionsRepository _repository;

  @override
  Future<Result<CameraOutcome>> call(CameraFacing params) async {
    try {
      return Success(await _repository.captureImage(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

/// Plays one haptic effect. Never throws.
final class PlayHaptic implements UseCase<void, HapticEffect> {
  const PlayHaptic(this._repository);

  final TestActionsRepository _repository;

  @override
  Future<Result<void>> call(HapticEffect params) async {
    try {
      await _repository.playHaptic(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

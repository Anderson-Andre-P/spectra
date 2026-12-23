import '../entities/action_outcomes.dart';

/// Things a test asks the phone to do. Implementations throw
/// `AppException`s; usecases turn them into failures.
abstract interface class TestActionsRepository {
  /// Opens the system camera and completes when it closes.
  Future<CameraOutcome> captureImage(CameraFacing facing);

  /// Plays [effect] once.
  Future<void> playHaptic(HapticEffect effect);
}

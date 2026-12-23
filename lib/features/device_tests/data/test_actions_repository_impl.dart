import '../../../core/platform/signal_test_channel.dart';
import '../domain/entities/action_outcomes.dart';
import '../domain/repositories/test_actions_repository.dart';
import 'models/signal_models.dart';

/// Maps the camera and haptic calls onto the actions port.
final class TestActionsRepositoryImpl implements TestActionsRepository {
  TestActionsRepositoryImpl(this._channel);

  final SignalTestChannel _channel;

  @override
  Future<CameraOutcome> captureImage(CameraFacing facing) async =>
      cameraOutcomeFrom(
        await _channel.captureImage(front: facing == CameraFacing.front),
      );

  @override
  Future<void> playHaptic(HapticEffect effect) =>
      _channel.haptic(hapticName(effect));
}

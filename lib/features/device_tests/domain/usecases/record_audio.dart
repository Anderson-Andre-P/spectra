import '../entities/hardware_readings.dart';
import '../repositories/test_hardware_repository.dart';

/// Records 3 s of microphone levels. Stream errors are the caller's to
/// handle (`onError`); cancelling the subscription discards the recording.
final class RecordAudio {
  const RecordAudio(this._repository);

  final TestHardwareRepository _repository;

  Stream<RecordingLevel> call() => _repository.record();
}

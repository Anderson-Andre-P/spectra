import '../entities/hardware_readings.dart';
import '../repositories/test_hardware_repository.dart';

/// The volume keys pressed while listened; the keys are consumed meanwhile,
/// so cancel the subscription when the test is left.
final class WatchVolumeKeys {
  const WatchVolumeKeys(this._repository);

  final TestHardwareRepository _repository;

  Stream<VolumeKey> call() => _repository.volumeKeys();
}

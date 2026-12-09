import '../repositories/test_hardware_repository.dart';

/// Whether headphones are connected: the current value, then each change.
/// Stream errors are the caller's to handle.
final class WatchHeadphones {
  const WatchHeadphones(this._repository);

  final TestHardwareRepository _repository;

  Stream<bool> call() => _repository.headphones();
}

import '../entities/motion_readings.dart';
import '../repositories/test_motion_repository.dart';

/// The compass heading, field strength and accuracy. Stream errors are the
/// caller's to handle.
final class WatchCompass {
  const WatchCompass(this._repository);

  final TestMotionRepository _repository;

  Stream<CompassReading> call() => _repository.compass();
}

/// The rotation rate per axis. Stream errors are the caller's to handle.
final class WatchGyroscope {
  const WatchGyroscope(this._repository);

  final TestMotionRepository _repository;

  Stream<GyroReading> call() => _repository.gyroscope();
}

/// How the phone is held, on each change. Stream errors are the caller's to
/// handle.
final class WatchOrientation {
  const WatchOrientation(this._repository);

  final TestMotionRepository _repository;

  Stream<ScreenOrientation> call() => _repository.orientation();
}

/// The screen turning off and on. Stream errors are the caller's to handle.
final class WatchPowerButton {
  const WatchPowerButton(this._repository);

  final TestMotionRepository _repository;

  Stream<ScreenPowerEvent> call() => _repository.powerButton();
}

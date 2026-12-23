import '../entities/motion_readings.dart';

/// Motion and screen events the tests watch. A stream errors with
/// `UnavailableException` when the phone lacks the source.
abstract interface class TestMotionRepository {
  Stream<CompassReading> compass();

  Stream<GyroReading> gyroscope();

  Stream<ScreenOrientation> orientation();

  Stream<PowerButtonEvent> powerButton();
}

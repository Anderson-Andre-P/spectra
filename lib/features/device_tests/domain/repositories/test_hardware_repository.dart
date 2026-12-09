import '../entities/hardware_readings.dart';

/// The hardware the interactive tests drive and read. Implementations throw
/// `AppException`s; usecases turn them into failures.
abstract interface class TestHardwareRepository {
  Future<void> run(OutputCommand c);

  /// A 3 s recording; closes when it ends. Cancelling discards it.
  Stream<RecordingLevel> record();

  /// Completes when playback ends.
  Future<void> playRecording();

  Future<void> discardRecording();

  Future<BiometricOutcome> authenticate(BiometricPromptText t);

  Stream<VolumeKey> volumeKeys();

  /// Whether headphones are connected: the current value, then each change.
  Stream<bool> headphones();

  Stream<SensorSample> sensors();

  /// `null` without a proximity sensor.
  Future<double?> proximityMaxCm();

  Future<ChargingReading> charging();

  /// `null` when the phone cannot tell.
  Future<bool?> bluetoothOn();
}

import 'package:equatable/equatable.dart';

/// Which speaker plays the test tone.
enum ToneOutput { speaker, earpiece }

/// One thing a test asks the hardware to do.
sealed class OutputCommand extends Equatable {
  const OutputCommand();

  @override
  List<Object?> get props => const [];
}

final class TorchSet extends OutputCommand {
  const TorchSet(this.on);

  final bool on;

  @override
  List<Object?> get props => [on];
}

final class ToneStarted extends OutputCommand {
  const ToneStarted(this.output);

  final ToneOutput output;

  @override
  List<Object?> get props => [output];
}

final class ToneStopped extends OutputCommand {
  const ToneStopped();
}

final class VibrationStarted extends OutputCommand {
  const VibrationStarted();
}

final class BluetoothSettingsOpened extends OutputCommand {
  const BluetoothSettingsOpened();
}

/// One microphone reading while recording: `level` is 0..1.
final class RecordingLevel extends Equatable {
  const RecordingLevel({required this.level, required this.elapsed});

  final double level;
  final Duration elapsed;

  @override
  List<Object?> get props => [level, elapsed];
}

enum BiometricOutcome {
  success,
  failed,
  canceled,
  noneEnrolled,
  unavailable,
  lockout,
}

/// Texts the system biometric prompt shows.
final class BiometricPromptText extends Equatable {
  const BiometricPromptText({
    required this.title,
    required this.subtitle,
    required this.cancel,
  });

  final String title;
  final String subtitle;
  final String cancel;

  @override
  List<Object?> get props => [title, subtitle, cancel];
}

enum VolumeKey { up, down }

/// One live sensor event; a field is `null` when it did not change or the
/// phone has no such sensor.
final class SensorSample extends Equatable {
  const SensorSample({this.lux, this.proximityCm, this.acceleration});

  final double? lux;
  final double? proximityCm;
  final List<double>? acceleration;

  @override
  List<Object?> get props => [lux, proximityCm, acceleration];
}

final class ChargingReading extends Equatable {
  const ChargingReading({
    this.plugged,
    this.currentUa,
    this.voltageMv,
    this.levelPercent,
  });

  final bool? plugged;
  final int? currentUa;
  final int? voltageMv;
  final int? levelPercent;

  @override
  List<Object?> get props => [plugged, currentUa, voltageMv, levelPercent];
}

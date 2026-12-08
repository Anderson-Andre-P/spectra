import 'package:equatable/equatable.dart';

/// What the phone reports it can do (a hardware capability check, not an
/// interactive test). `null` means it could not be determined.
final class CapabilityTests extends Equatable {
  const CapabilityTests({
    this.display,
    this.multitouchPoints,
    this.flashlight,
    this.loudspeaker,
    this.microphone,
    this.proximity,
    this.lightSensor,
    this.vibration,
    this.fingerprint,
    this.volumeButtons,
  });

  final bool? display;
  final int? multitouchPoints;
  final bool? flashlight;
  final bool? loudspeaker;
  final bool? microphone;
  final bool? proximity;
  final bool? lightSensor;
  final bool? vibration;
  final bool? fingerprint;
  final bool? volumeButtons;

  @override
  List<Object?> get props => [
    display,
    multitouchPoints,
    flashlight,
    loudspeaker,
    microphone,
    proximity,
    lightSensor,
    vibration,
    fingerprint,
    volumeButtons,
  ];
}

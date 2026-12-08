import '../../domain/entities/capability_tests.dart';
import 'map_reader.dart';

/// Builds [CapabilityTests] from the native `tests` section.
CapabilityTests testsFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return CapabilityTests(
    display: m.boolean('display'),
    multitouchPoints: m.integer('multitouchPoints'),
    flashlight: m.boolean('flashlight'),
    loudspeaker: m.boolean('loudspeaker'),
    microphone: m.boolean('microphone'),
    proximity: m.boolean('proximity'),
    lightSensor: m.boolean('lightSensor'),
    vibration: m.boolean('vibration'),
    fingerprint: m.boolean('fingerprint'),
    volumeButtons: m.boolean('volumeButtons'),
  );
}

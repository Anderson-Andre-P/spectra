import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_capabilities.dart';

/// Which tests each native capability key decides. A key that is `false`
/// makes its tests unavailable; `null` or absent leaves them available.
const _keyTests = <String, List<DeviceTest>>{
  'display': [DeviceTest.display],
  'loudspeaker': [DeviceTest.loudspeaker],
  'earpiece': [DeviceTest.earpiece],
  'microphone': [DeviceTest.microphone],
  'vibration': [DeviceTest.vibration],
  'lightSensor': [DeviceTest.lightSensor],
  'proximity': [DeviceTest.proximity],
  'accelerometer': [DeviceTest.accelerometer],
  'battery': [DeviceTest.charging],
  'bluetooth': [DeviceTest.bluetooth],
  'flashlight': [DeviceTest.flashlight],
  'fingerprint': [DeviceTest.fingerprint],
  'volumeButtons': [DeviceTest.volumeUp, DeviceTest.volumeDown],
};

/// Builds [TestCapabilities] from the native `tests` section.
TestCapabilities testCapabilitiesFromMap(Map<String, Object?> raw) {
  final unavailable = <DeviceTest>{};
  for (final entry in _keyTests.entries) {
    if (raw[entry.key] == false) unavailable.addAll(entry.value);
  }
  final points = raw['multitouchPoints'];
  return TestCapabilities(
    unavailable: unavailable,
    maxTouchPoints: points is num ? points.toInt() : null,
  );
}

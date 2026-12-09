import 'package:material_ui/material_ui.dart';

import '../domain/entities/device_test.dart';

/// The glyph of each test, matched to the frame's icon components (frame
/// 36). Multitouch (two target rings) and the accelerometer (a ring with
/// an off-centre dot) have no exact Material glyph; these are the
/// closest.
IconData testIcon(DeviceTest test) => switch (test) {
  DeviceTest.display => Icons.smartphone,
  DeviceTest.touchscreen => Icons.touch_app,
  DeviceTest.multitouch => Icons.bubble_chart_outlined,
  DeviceTest.loudspeaker => Icons.volume_up,
  DeviceTest.earpiece => Icons.phone_in_talk,
  DeviceTest.microphone => Icons.mic,
  DeviceTest.vibration => Icons.vibration,
  DeviceTest.lightSensor => Icons.light_mode,
  DeviceTest.proximity => Icons.sensors,
  DeviceTest.accelerometer => Icons.adjust,
  DeviceTest.charging => Icons.battery_charging_full,
  DeviceTest.bluetooth => Icons.bluetooth,
  DeviceTest.flashlight => Icons.flashlight_on,
  DeviceTest.fingerprint => Icons.fingerprint,
  DeviceTest.volumeUp => Icons.volume_up,
  DeviceTest.volumeDown => Icons.volume_down,
};

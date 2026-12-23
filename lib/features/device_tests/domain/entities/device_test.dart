/// The groups the tests are listed under, in list order.
enum TestGroup {
  screen,
  sound,
  buttons,
  sensors,
  connectivity,
  camera,
  security,
}

/// How a test ends: the person confirms, or the test decides on its own.
enum TestKind { confirm, auto }

/// Every hardware test, in list order (which is also the "next test" order):
/// the tests of a group are contiguous and the groups follow [TestGroup].
enum DeviceTest {
  display('tela', TestGroup.screen, TestKind.confirm, flutterOnly: true),
  touchscreen(
    'touchscreen',
    TestGroup.screen,
    TestKind.auto,
    flutterOnly: true,
  ),
  multitouch('multitoque', TestGroup.screen, TestKind.auto, flutterOnly: true),
  loudspeaker('alto-falante', TestGroup.sound, TestKind.confirm),
  earpiece('alto-falante-chamada', TestGroup.sound, TestKind.confirm),
  microphone('microfone', TestGroup.sound, TestKind.auto),
  vibration('vibracao', TestGroup.sound, TestKind.confirm),
  volumeUp('volume-mais', TestGroup.buttons, TestKind.auto),
  volumeDown('volume-menos', TestGroup.buttons, TestKind.auto),
  proximity('proximidade', TestGroup.sensors, TestKind.auto),
  lightSensor('sensor-de-luz', TestGroup.sensors, TestKind.auto),
  accelerometer('acelerometro', TestGroup.sensors, TestKind.auto),
  bluetooth('bluetooth', TestGroup.connectivity, TestKind.auto),
  flashlight('lanterna', TestGroup.camera, TestKind.confirm),
  fingerprint('digital', TestGroup.security, TestKind.auto),
  charging('carregamento', TestGroup.security, TestKind.auto);

  const DeviceTest(
    this.slug,
    this.group,
    this.kind, {
    this.flutterOnly = false,
  });

  /// The route segment of this test.
  final String slug;
  final TestGroup group;
  final TestKind kind;

  /// True when Flutter alone can run it (no native side needed).
  final bool flutterOnly;

  /// The test with this [slug], or null when there is none.
  static DeviceTest? fromSlug(String slug) {
    for (final t in values) {
      if (t.slug == slug) return t;
    }
    return null;
  }
}

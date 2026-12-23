import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/tests_overview.dart';

TestRun run(DeviceTest t, TestResult r, [DateTime? at]) =>
    TestRun(test: t, result: r, at: at ?? DateTime(2026, 12, 9, 14, 32));

void main() {
  group('DeviceTest', () {
    test('pins every slug and group', () {
      const expected = {
        DeviceTest.display: ('tela', TestGroup.screen),
        DeviceTest.touchscreen: ('touchscreen', TestGroup.screen),
        DeviceTest.multitouch: ('multitoque', TestGroup.screen),
        DeviceTest.loudspeaker: ('alto-falante', TestGroup.sound),
        DeviceTest.earpiece: ('alto-falante-chamada', TestGroup.sound),
        DeviceTest.microphone: ('microfone', TestGroup.sound),
        DeviceTest.vibration: ('vibracao', TestGroup.sound),
        DeviceTest.haptics: ('haptica', TestGroup.sound),
        DeviceTest.volumeUp: ('volume-mais', TestGroup.buttons),
        DeviceTest.volumeDown: ('volume-menos', TestGroup.buttons),
        DeviceTest.powerButton: ('botao-power', TestGroup.buttons),
        DeviceTest.proximity: ('proximidade', TestGroup.sensors),
        DeviceTest.lightSensor: ('sensor-de-luz', TestGroup.sensors),
        DeviceTest.accelerometer: ('acelerometro', TestGroup.sensors),
        DeviceTest.compass: ('bussola', TestGroup.sensors),
        DeviceTest.gyroscope: ('giroscopio', TestGroup.sensors),
        DeviceTest.rotation: ('rotacao', TestGroup.sensors),
        DeviceTest.wifi: ('wifi', TestGroup.connectivity),
        DeviceTest.gps: ('gps', TestGroup.connectivity),
        DeviceTest.bluetooth: ('bluetooth', TestGroup.connectivity),
        DeviceTest.sim: ('sim', TestGroup.connectivity),
        DeviceTest.flashlight: ('lanterna', TestGroup.camera),
        DeviceTest.rearCamera: ('camera-traseira', TestGroup.camera),
        DeviceTest.frontCamera: ('camera-frontal', TestGroup.camera),
        DeviceTest.fingerprint: ('digital', TestGroup.security),
        DeviceTest.charging: ('carregamento', TestGroup.security),
      };

      expect(expected.length, DeviceTest.values.length);
      expect(DeviceTest.values, expected.keys.toList());
      for (final e in expected.entries) {
        expect(e.key.slug, e.value.$1, reason: e.key.name);
        expect(e.key.group, e.value.$2, reason: e.key.name);
        expect(DeviceTest.fromSlug(e.value.$1), e.key);
      }
      expect(DeviceTest.fromSlug('nope'), isNull);
    });

    test('flutterOnly and kinds', () {
      final only = DeviceTest.values.where((t) => t.flutterOnly).toList();
      expect(only, [
        DeviceTest.display,
        DeviceTest.touchscreen,
        DeviceTest.multitouch,
      ]);
      final confirm = DeviceTest.values
          .where((t) => t.kind == TestKind.confirm)
          .toList();
      expect(confirm, [
        DeviceTest.display,
        DeviceTest.loudspeaker,
        DeviceTest.earpiece,
        DeviceTest.vibration,
        DeviceTest.haptics,
        DeviceTest.compass,
        DeviceTest.gyroscope,
        DeviceTest.wifi,
        DeviceTest.gps,
        DeviceTest.sim,
        DeviceTest.flashlight,
        DeviceTest.rearCamera,
        DeviceTest.frontCamera,
      ]);
      expect(DeviceTest.fingerprint.group, TestGroup.security);
    });
  });

  group('TestCapabilities', () {
    test('flutterOnly leaves three tests', () {
      expect(const TestCapabilities.flutterOnly().available, [
        DeviceTest.display,
        DeviceTest.touchscreen,
        DeviceTest.multitouch,
      ]);
    });

    test('fewer than 2 touch points disables multitouch', () {
      const c = TestCapabilities(maxTouchPoints: 1);
      expect(c.isAvailable(DeviceTest.multitouch), isFalse);
      expect(
        const TestCapabilities(maxTouchPoints: 5)
            .isAvailable(DeviceTest.multitouch),
        isTrue,
      );
      expect(
        const TestCapabilities().isAvailable(DeviceTest.multitouch),
        isTrue,
      );
    });
  });

  group('TestsOverview', () {
    test('nextAvailable is null at the end of flutterOnly', () {
      const o = TestsOverview(
        runs: {},
        capabilities: TestCapabilities.flutterOnly(),
      );
      expect(o.firstAvailable, DeviceTest.display);
      expect(o.nextAvailable(DeviceTest.multitouch), isNull);
    });

    test('skips unavailable tests', () {
      const o = TestsOverview(
        runs: {},
        capabilities: TestCapabilities(unavailable: {DeviceTest.microphone}),
      );
      expect(o.nextAvailable(DeviceTest.earpiece), DeviceTest.vibration);
    });

    test('volume shares one screen', () {
      const o = TestsOverview(runs: {}, capabilities: TestCapabilities());
      expect(o.nextAvailable(DeviceTest.haptics), DeviceTest.volumeUp);
      expect(o.nextAvailable(DeviceTest.volumeUp), DeviceTest.powerButton);
    });

    test('volume down is reachable when volume up is missing', () {
      const o = TestsOverview(
        runs: {},
        capabilities: TestCapabilities(unavailable: {DeviceTest.volumeUp}),
      );
      expect(o.nextAvailable(DeviceTest.haptics), DeviceTest.volumeDown);
      expect(o.nextAvailable(DeviceTest.volumeDown), DeviceTest.powerButton);
    });

    test('summary counts only available tests', () {
      final o = TestsOverview(
        runs: {
          DeviceTest.display: run(DeviceTest.display, TestResult.passed),
          DeviceTest.touchscreen: run(
            DeviceTest.touchscreen,
            TestResult.failed,
          ),
          DeviceTest.multitouch: run(DeviceTest.multitouch, TestResult.skipped),
          DeviceTest.fingerprint: run(
            DeviceTest.fingerprint,
            TestResult.failed,
            DateTime(2027),
          ),
        },
        capabilities: const TestCapabilities(
          unavailable: {DeviceTest.fingerprint},
        ),
      );
      final s = o.summary;
      expect(s.available, 25);
      expect(s.passed, 1);
      expect(s.failed, 1);
      expect(s.tested, 2);
      expect(s.last, DateTime(2026, 12, 9, 14, 32));
    });

    test('empty summary has no last', () {
      const o = TestsOverview(runs: {}, capabilities: TestCapabilities());
      expect(o.summary.last, isNull);
      expect(o.summary.tested, 0);
    });

    test('last is the newest run', () {
      final o = TestsOverview(
        runs: {
          DeviceTest.display: run(
            DeviceTest.display,
            TestResult.passed,
            DateTime(2026, 1, 1),
          ),
          DeviceTest.touchscreen: run(
            DeviceTest.touchscreen,
            TestResult.passed,
            DateTime(2025, 1, 1),
          ),
        },
        capabilities: const TestCapabilities(),
      );
      expect(o.summary.last, DateTime(2026, 1, 1));
    });
  });
}

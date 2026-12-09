import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/tests_overview.dart';

TestRun run(DeviceTest t, TestResult r, [DateTime? at]) =>
    TestRun(test: t, result: r, at: at ?? DateTime(2026, 12, 9, 14, 32));

void main() {
  group('DeviceTest', () {
    test('has 16 tests and slugs round-trip', () {
      expect(DeviceTest.values.length, 16);
      for (final t in DeviceTest.values) {
        expect(DeviceTest.fromSlug(t.slug), t);
      }
      expect(DeviceTest.fromSlug('nope'), isNull);
      expect(DeviceTest.display.slug, 'tela');
      expect(DeviceTest.volumeDown.slug, 'volume-menos');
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
        DeviceTest.flashlight,
      ]);
      expect(DeviceTest.fingerprint.group, TestGroup.buttons);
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
      expect(o.nextAvailable(DeviceTest.fingerprint), DeviceTest.volumeUp);
      expect(o.nextAvailable(DeviceTest.volumeUp), isNull);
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
      expect(s.available, 15);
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

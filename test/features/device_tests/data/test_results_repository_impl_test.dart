import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device_tests/data/test_results_repository_impl.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';

Future<TestResultsRepositoryImpl> _repo(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return TestResultsRepositoryImpl(await SharedPreferences.getInstance());
}

void main() {
  test('save then all round-trips the run', () async {
    final repo = await _repo({});
    final run = TestRun(
      test: DeviceTest.proximity,
      result: TestResult.failed,
      at: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    );

    await repo.save(run);

    expect(await repo.all(), {DeviceTest.proximity: run});
  });

  test(
    'stores the value as result@epochMillis under tests.last.<name>',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await TestResultsRepositoryImpl(prefs).save(
        TestRun(
          test: DeviceTest.volumeUp,
          result: TestResult.passed,
          at: DateTime.fromMillisecondsSinceEpoch(42),
        ),
      );

      expect(prefs.getString('tests.last.volumeUp'), 'passed@42');
    },
  );

  test('ignores values that do not parse', () async {
    final repo = await _repo({
      'tests.last.display': 'passed@abc',
      'tests.last.touchscreen': 'sepia@123',
      'tests.last.multitouch': '',
      'tests.last.loudspeaker': 'passed',
      'tests.last.earpiece': 'passed@1@2',
      'tests.last.microphone': 5,
      'tests.last.unknownTest': 'passed@123',
      'tests.last.bluetooth': 'skipped@123',
      'tests.last.charging': 'passed@99999999999999999',
      'tests.last.flashlight': '@5',
    });

    final runs = await repo.all();

    expect(runs.keys, [DeviceTest.bluetooth]);
    expect(runs[DeviceTest.bluetooth]!.result, TestResult.skipped);
  });

  test('changes emits after each save', () async {
    final repo = await _repo({});
    final emitted = expectLater(repo.changes, emits(null));

    await repo.save(
      TestRun(
        test: DeviceTest.display,
        result: TestResult.passed,
        at: DateTime.fromMillisecondsSinceEpoch(1),
      ),
    );

    await emitted;
  });

  test('a failed write throws and does not emit changes', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = TestResultsRepositoryImpl(_FailingPrefs());
    var emitted = false;
    repo.changes.listen((_) => emitted = true);

    await expectLater(
      repo.save(
        TestRun(
          test: DeviceTest.display,
          result: TestResult.passed,
          at: DateTime.fromMillisecondsSinceEpoch(1),
        ),
      ),
      throwsA(isA<AppException>()),
    );
    await Future<void>.delayed(Duration.zero);

    expect(emitted, isFalse);
  });
}

class _FailingPrefs implements SharedPreferences {
  @override
  Future<bool> setString(String key, String value) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

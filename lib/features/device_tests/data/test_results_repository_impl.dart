import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/app_exception.dart';
import '../domain/entities/device_test.dart';
import '../domain/entities/test_run.dart';
import '../domain/repositories/test_results_repository.dart';

/// Keeps each test's last run in [SharedPreferences] under
/// `tests.last.<DeviceTest.name>` as `'<TestResult.name>@<epochMillis>'`.
/// A value that does not parse counts as no run.
final class TestResultsRepositoryImpl implements TestResultsRepository {
  TestResultsRepositoryImpl(this._prefs);

  static const keyPrefix = 'tests.last.';

  final SharedPreferences _prefs;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Map<DeviceTest, TestRun>> all() async {
    final runs = <DeviceTest, TestRun>{};
    for (final test in DeviceTest.values) {
      final run = _parse(test, _prefs.get('$keyPrefix${test.name}'));
      if (run != null) runs[test] = run;
    }
    return runs;
  }

  @override
  Future<void> save(TestRun run) async {
    final stored = await _prefs.setString(
      '$keyPrefix${run.test.name}',
      '${run.result.name}@${run.at.millisecondsSinceEpoch}',
    );
    if (!stored) throw const AppException('Could not save the test result');
    _changes.add(null);
  }

  TestRun? _parse(DeviceTest test, Object? raw) {
    if (raw is! String) return null;
    final parts = raw.split('@');
    if (parts.length != 2) return null;
    final millis = int.tryParse(parts[1]);
    if (millis == null) return null;
    for (final r in TestResult.values) {
      if (r.name == parts[0]) {
        try {
          return TestRun(
            test: test,
            result: r,
            at: DateTime.fromMillisecondsSinceEpoch(millis),
          );
        } on RangeError {
          return null;
        }
      }
    }
    return null;
  }
}

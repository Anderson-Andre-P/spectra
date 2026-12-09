import '../entities/device_test.dart';
import '../entities/test_run.dart';

/// The last run of each hardware test.
abstract interface class TestResultsRepository {
  /// The stored runs. A test whose stored value cannot be read has no entry.
  Future<Map<DeviceTest, TestRun>> all();

  /// Replaces the stored run of [run].test.
  Future<void> save(TestRun run);

  /// Emits after each [save].
  Stream<void> get changes;
}

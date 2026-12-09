import '../entities/reading_sample.dart';

/// The readings recorded in the background while the app was not open.
abstract interface class HistoryRepository {
  /// The stored samples at or after [t], oldest first.
  Future<List<ReadingSample>> since(DateTime t);

  /// Starts the background recording, only when the user keeps it on.
  Future<void> start();
}

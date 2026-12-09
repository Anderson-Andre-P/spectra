/// The user's choice to record the device history while the app is closed.
abstract interface class BackgroundHistoryRepository {
  /// Whether recording is on. `false` where the platform has no service.
  /// Throws an `AppException` when the platform fails.
  Future<bool> isEnabled();

  /// Saves the choice and starts or stops the recording to match it.
  Future<void> setEnabled(bool enabled);
}

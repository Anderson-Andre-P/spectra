import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/test_access.dart';
import '../domain/usecases/test_access_usecases.dart';

/// Where a test that needs a permission stands, for the screen to pick what
/// to show.
enum SignalAccess {
  /// Not read yet.
  checking,

  /// Granted: the test runs.
  granted,

  /// Not granted: show the app's own dialog (`AppPermissionDialog`), then
  /// send the bloc's "allowed" event, which shows the system prompt.
  denied,

  /// Refused for good: only the app settings can grant it (send the bloc's
  /// "settings requested" event).
  blocked,

  /// The permission could not be read.
  unavailable,
}

/// Reads and asks one permission for a bloc, turning the usecases' results
/// into a [SignalAccess].
final class SignalAccessGate {
  const SignalAccessGate(
    this._permission,
    this._check,
    this._request,
    this._openSettings,
  );

  final TestPermission _permission;
  final CheckTestAccess _check;
  final RequestTestAccess _request;
  final OpenTestSettings _openSettings;

  Future<SignalAccess> check() async => _of(await _check(_permission));

  /// Shows the system prompt. Call it only after the app's own dialog.
  Future<SignalAccess> request() async => _of(await _request(_permission));

  Future<void> openSettings() async {
    await _openSettings(const NoParams());
  }

  static SignalAccess _of(Result<TestAccess> result) => switch (result) {
    Success(:final value) => switch (value) {
      TestAccess.granted => SignalAccess.granted,
      TestAccess.denied => SignalAccess.denied,
      TestAccess.blocked => SignalAccess.blocked,
    },
    ResultFailure() => SignalAccess.unavailable,
  };
}

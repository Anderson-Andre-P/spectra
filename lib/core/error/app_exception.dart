/// Base for exceptions **thrown** by infrastructure (the platform channel).
///
/// Distinct from `Failure` (`failure.dart`), which is the value a usecase
/// *returns* in a `Result`. A usecase catches an [AppException] and maps it
/// to a `Failure` (see `failure_mapper.dart`).
class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  final String message;

  /// The lower-level error this wraps, if any.
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() =>
      '$runtimeType: $message${cause != null ? ' (cause: $cause)' : ''}';
}

/// The platform has no source for this reading (iOS, a missing sensor, a
/// restricted file).
final class UnavailableException extends AppException {
  const UnavailableException(super.message, {super.cause, super.stackTrace});
}

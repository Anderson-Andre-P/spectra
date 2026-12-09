import 'app_exception.dart';
import 'failure.dart';

/// Turns anything a repository or datasource threw into the [Failure] a
/// usecase returns. Unknown errors become [UnexpectedFailure].
Failure mapExceptionToFailure(Object error) => switch (error) {
  UnavailableException() => const UnavailableFailure(),
  _ => const UnexpectedFailure(),
};

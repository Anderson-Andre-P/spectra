import 'package:equatable/equatable.dart';

/// Base type for every recoverable error surfaced by a usecase.
///
/// It carries no text: the words depend on the language, so the UI turns a
/// [Failure] into copy with `CommonStrings.of(context).failure`. `sealed` so
/// that `switch` is exhaustive: adding a subtype forces every call site to
/// handle it (no `default` clause).
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

/// Fallback for anything not mapped to a more specific failure.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}

/// The device or the operating system does not expose this reading.
final class UnavailableFailure extends Failure {
  const UnavailableFailure();
}

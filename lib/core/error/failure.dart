import 'package:equatable/equatable.dart';

/// Base type for every recoverable error surfaced by a usecase.
///
/// `sealed` so a `switch` over a [Failure] is exhaustive: adding a subtype
/// forces every call site to handle it (no `default` clause).
sealed class Failure extends Equatable {
  const Failure(this.message);

  /// Human-readable, user-facing (pt-BR). Widgets may show this directly.
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Fallback for anything not mapped to a more specific failure.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Algo deu errado. Tente de novo.']);
}

/// The device or the operating system does not expose this reading.
final class UnavailableFailure extends Failure {
  const UnavailableFailure([
    super.message = 'Este dado não está disponível neste aparelho.',
  ]);
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/authenticate_fingerprint.dart';

sealed class FingerprintEvent extends Equatable {
  const FingerprintEvent();

  @override
  List<Object?> get props => const [];
}

/// "Ler digital": show the system prompt with [prompt]'s texts.
final class FingerprintScanRequested extends FingerprintEvent {
  const FingerprintScanRequested(this.prompt);

  final BiometricPromptText prompt;

  @override
  List<Object?> get props => [prompt];
}

/// "Repetir" on the result: back to the start, nothing scanned.
final class FingerprintReset extends FingerprintEvent {
  const FingerprintReset();
}

enum FingerprintPhase {
  idle,
  scanning,
  recognized,

  /// The sensor did not match (or locked out).
  rejected,
  noneEnrolled,
  unavailable,
}

final class FingerprintState extends Equatable {
  const FingerprintState({this.phase = FingerprintPhase.idle});

  final FingerprintPhase phase;

  @override
  List<Object?> get props => [phase];
}

/// The fingerprint test: the system prompt answers, the test follows it.
/// Cancelling the prompt leaves the test where it was.
class FingerprintBloc extends Bloc<FingerprintEvent, FingerprintState> {
  FingerprintBloc(this._authenticate) : super(const FingerprintState()) {
    on<FingerprintScanRequested>(_onScan, transformer: droppable());
    on<FingerprintReset>((event, emit) => emit(const FingerprintState()));
  }

  final AuthenticateFingerprint _authenticate;

  Future<void> _onScan(
    FingerprintScanRequested event,
    Emitter<FingerprintState> emit,
  ) async {
    emit(const FingerprintState(phase: FingerprintPhase.scanning));
    final result = await _authenticate(event.prompt);
    emit(
      FingerprintState(
        phase: switch (result) {
          Success(:final value) => switch (value) {
            BiometricOutcome.success => FingerprintPhase.recognized,
            BiometricOutcome.failed ||
            BiometricOutcome.lockout => FingerprintPhase.rejected,
            BiometricOutcome.canceled => FingerprintPhase.idle,
            BiometricOutcome.noneEnrolled => FingerprintPhase.noneEnrolled,
            BiometricOutcome.unavailable => FingerprintPhase.unavailable,
          },
          ResultFailure() => FingerprintPhase.unavailable,
        },
      ),
    );
  }
}

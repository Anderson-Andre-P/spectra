import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../domain/entities/action_outcomes.dart';
import '../domain/usecases/test_actions_usecases.dart';

sealed class CameraTestEvent extends Equatable {
  const CameraTestEvent();

  @override
  List<Object?> get props => const [];
}

/// "Abrir câmera" (or "Repetir"): open the system camera. Ignored while it
/// is open.
final class CameraOpened extends CameraTestEvent {
  const CameraOpened();
}

enum CameraTestPhase { idle, opening, done }

final class CameraTestState extends Equatable {
  const CameraTestState({this.phase = CameraTestPhase.idle, this.outcome});

  final CameraTestPhase phase;

  /// How the camera ended; `null` until it did.
  final CameraOutcome? outcome;

  /// A picture was taken.
  bool get passed => outcome == CameraOutcome.ok;

  @override
  List<Object?> get props => [phase, outcome];
}

/// The rear or front camera test, with the system camera app.
class CameraTestBloc extends Bloc<CameraTestEvent, CameraTestState> {
  CameraTestBloc(this.facing, this._capture) : super(const CameraTestState()) {
    on<CameraOpened>(_onOpened, transformer: droppable());
  }

  /// The camera under test.
  final CameraFacing facing;
  final CaptureCamera _capture;

  Future<void> _onOpened(
    CameraOpened event,
    Emitter<CameraTestState> emit,
  ) async {
    emit(const CameraTestState(phase: CameraTestPhase.opening));
    final result = await _capture(facing);
    emit(
      CameraTestState(
        phase: CameraTestPhase.done,
        outcome: switch (result) {
          Success(:final value) => value,
          ResultFailure() => CameraOutcome.unavailable,
        },
      ),
    );
  }
}

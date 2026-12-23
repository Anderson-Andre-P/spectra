import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/run_output.dart';

sealed class TorchEvent extends Equatable {
  const TorchEvent();

  @override
  List<Object?> get props => const [];
}

/// The button: switch the LED.
final class TorchToggled extends TorchEvent {
  const TorchToggled();
}

final class TorchState extends Equatable {
  const TorchState({this.on = false, this.unavailable = false});

  final bool on;

  /// The phone has no torch to drive (or refused).
  final bool unavailable;

  @override
  List<Object?> get props => [on, unavailable];
}

/// The flashlight test: the LED follows the button. Closing the bloc (the
/// test is left) turns it off.
class TorchBloc extends Bloc<TorchEvent, TorchState> {
  TorchBloc(this._run) : super(const TorchState()) {
    on<TorchToggled>(_onToggled, transformer: droppable());
  }

  final RunOutput _run;

  Future<void> _onToggled(TorchToggled event, Emitter<TorchState> emit) async {
    final next = !state.on;
    final result = await _run(TorchSet(next));
    emit(switch (result) {
      Success() => TorchState(on: next),
      ResultFailure() => TorchState(on: state.on, unavailable: true),
    });
  }

  @override
  Future<void> close() async {
    if (state.on) await _run(const TorchSet(false));
    return super.close();
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/run_output.dart';

sealed class VibrationEvent extends Equatable {
  const VibrationEvent();

  @override
  List<Object?> get props => const [];
}

/// The button: play the pattern.
final class VibrateRequested extends VibrationEvent {
  const VibrateRequested();
}

final class VibrationState extends Equatable {
  const VibrationState({
    this.vibrating = false,
    this.played = false,
    this.unavailable = false,
  });

  final bool vibrating;

  /// The pattern played at least once.
  final bool played;
  final bool unavailable;

  @override
  List<Object?> get props => [vibrating, played, unavailable];
}

/// The vibration test: the pattern plays on the button and [vibrating] holds
/// while it lasts. Whether it was felt is the person's to say.
class VibrationBloc extends Bloc<VibrationEvent, VibrationState> {
  VibrationBloc(
    this._run, {
    this.patternLength = const Duration(milliseconds: 1100),
  }) : super(const VibrationState()) {
    on<VibrateRequested>(_onRequested, transformer: droppable());
  }

  /// 150 + 100 + 600 + 100 + 150 ms, the native pattern.
  final Duration patternLength;
  final RunOutput _run;

  Future<void> _onRequested(
    VibrateRequested event,
    Emitter<VibrationState> emit,
  ) async {
    final result = await _run(const VibrationStarted());
    if (result is ResultFailure) {
      emit(const VibrationState(unavailable: true));
      return;
    }
    emit(const VibrationState(vibrating: true, played: true));
    await Future<void>.delayed(patternLength);
    emit(const VibrationState(played: true));
  }
}

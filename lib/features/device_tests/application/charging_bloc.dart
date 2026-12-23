import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/read_charging.dart';

sealed class ChargingEvent extends Equatable {
  const ChargingEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: read the charger now and every [ChargingBloc.interval].
/// It stops when the bloc closes.
final class ChargingStarted extends ChargingEvent {
  const ChargingStarted();
}

/// "Repetir": forget what was seen.
final class ChargingReset extends ChargingEvent {
  const ChargingReset();
}

final class ChargingState extends Equatable {
  const ChargingState({
    this.reading,
    this.connectedSeen = false,
    this.removedSeen = false,
    this.unavailable = false,
  });

  /// The latest reading; `null` before the first one.
  final ChargingReading? reading;

  /// A charger was plugged in (or was there from the start).
  final bool connectedSeen;

  /// It was unplugged after being plugged.
  final bool removedSeen;

  /// The phone cannot say whether it is plugged.
  final bool unavailable;

  bool get passed => connectedSeen && removedSeen;

  @override
  List<Object?> get props => [reading, connectedSeen, removedSeen, unavailable];
}

/// The charging test: it passes when a charger is seen plugged in and then
/// taken out.
class ChargingBloc extends Bloc<ChargingEvent, ChargingState> {
  ChargingBloc(this._read, {this.interval = const Duration(seconds: 2)})
    : super(const ChargingState()) {
    on<ChargingEvent>(
      (event, emit) => switch (event) {
        ChargingStarted() => _poll(emit),
        ChargingReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  final ReadCharging _read;
  final Duration interval;

  Future<void> _onReset(Emitter<ChargingState> emit) async {
    emit(const ChargingState());
    await _poll(emit);
  }

  Future<void> _poll(Emitter<ChargingState> emit) async {
    while (!emit.isDone) {
      final result = await _read(const NoParams());
      if (emit.isDone) return;
      switch (result) {
        case Success(:final value):
          final plugged = value.plugged;
          if (plugged == null) {
            emit(ChargingState(reading: value, unavailable: true));
            return;
          }
          emit(
            ChargingState(
              reading: value,
              connectedSeen: state.connectedSeen || plugged,
              removedSeen:
                  state.removedSeen || (!plugged && state.connectedSeen),
            ),
          );
        case ResultFailure():
          emit(const ChargingState(unavailable: true));
          return;
      }
      await Future<void>.delayed(interval);
    }
  }
}

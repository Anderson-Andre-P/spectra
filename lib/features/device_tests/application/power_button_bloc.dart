import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/usecases/watch_motion.dart';

sealed class PowerButtonEvent extends Equatable {
  const PowerButtonEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: listen to the screen turning off and on. Never pause
/// it with the app lifecycle: the screen turning off pauses the app, and
/// that is what the test waits for. It stops when the bloc closes.
final class PowerButtonStarted extends PowerButtonEvent {
  const PowerButtonStarted();
}

/// "Repetir": wait for the screen to turn off and on again.
final class PowerButtonReset extends PowerButtonEvent {
  const PowerButtonReset();
}

final class PowerButtonState extends Equatable {
  const PowerButtonState({
    this.screenOffSeen = false,
    this.screenOnSeen = false,
    this.failed = false,
  });

  /// The screen turned off.
  final bool screenOffSeen;

  /// The screen turned on after it had turned off.
  final bool screenOnSeen;

  /// The events could not be listened to.
  final bool failed;

  /// The button turned the screen off and on again.
  bool get passed => screenOffSeen && screenOnSeen;

  @override
  List<Object?> get props => [screenOffSeen, screenOnSeen, failed];
}

/// The power button test: it passes when the screen turns off and on.
class PowerButtonBloc extends Bloc<PowerButtonEvent, PowerButtonState> {
  PowerButtonBloc(this._watch) : super(const PowerButtonState()) {
    on<PowerButtonEvent>(
      (event, emit) => switch (event) {
        PowerButtonStarted() => _listen(emit),
        PowerButtonReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  final WatchPowerButton _watch;

  Future<void> _onReset(Emitter<PowerButtonState> emit) async {
    emit(const PowerButtonState());
    await _listen(emit);
  }

  Future<void> _listen(Emitter<PowerButtonState> emit) => emit.forEach(
    _watch(),
    onData: (e) => switch (e) {
      // An "on" before any "off" is the screen waking up, not a press.
      ScreenPowerEvent.screenOff => PowerButtonState(
        screenOffSeen: true,
        screenOnSeen: state.screenOnSeen,
      ),
      ScreenPowerEvent.screenOn => PowerButtonState(
        screenOffSeen: state.screenOffSeen,
        screenOnSeen: state.screenOffSeen,
      ),
    },
    onError: (_, _) => PowerButtonState(
      screenOffSeen: state.screenOffSeen,
      screenOnSeen: state.screenOnSeen,
      failed: true,
    ),
  );
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/usecases/watch_motion.dart';

sealed class CompassEvent extends Equatable {
  const CompassEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen is seen: listen to the compass.
final class CompassStarted extends CompassEvent {
  const CompassStarted();
}

/// The screen is covered or the app went to the background.
final class CompassPaused extends CompassEvent {
  const CompassPaused();
}

/// "Repetir": forget how far the phone was turned.
final class CompassReset extends CompassEvent {
  const CompassReset();
}

final class CompassState extends Equatable {
  const CompassState({
    this.reading,
    this.turnedDeg = 0,
    this.referenceDeg,
    this.failed = false,
  });

  /// The latest reading; `null` before the first one.
  final CompassReading? reading;

  /// How far the phone was turned since the start, in degrees, counting
  /// every turn (a full circle is 360).
  final double turnedDeg;

  /// The heading the next turn is measured from.
  final double? referenceDeg;

  /// The phone has no magnetometer or accelerometer.
  final bool failed;

  /// The phone was turned [CompassBloc.passDegrees] or more: the compass
  /// follows the movement.
  bool get passed => turnedDeg >= CompassBloc.passDegrees;

  @override
  List<Object?> get props => [reading, turnedDeg, referenceDeg, failed];
}

/// The compass test: heading, field strength and accuracy while the phone is
/// turned.
class CompassBloc extends Bloc<CompassEvent, CompassState> {
  /// The turn that passes the test.
  static const passDegrees = 90.0;

  /// Turns smaller than this are noise and are not counted.
  static const noiseDegrees = 1.0;

  CompassBloc(this._watch) : super(const CompassState()) {
    on<CompassEvent>(
      (event, emit) => switch (event) {
        CompassStarted() => _onStarted(emit),
        CompassPaused() => Future<void>.value(),
        CompassReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  final WatchCompass _watch;

  Future<void> _onReset(Emitter<CompassState> emit) async {
    emit(CompassState(reading: state.reading));
    await _onStarted(emit);
  }

  Future<void> _onStarted(Emitter<CompassState> emit) => emit.forEach(
    _watch(),
    onData: _onReading,
    onError: (_, _) => CompassState(
      reading: state.reading,
      turnedDeg: state.turnedDeg,
      referenceDeg: state.referenceDeg,
      failed: true,
    ),
  );

  CompassState _onReading(CompassReading r) {
    final reference = state.referenceDeg;
    if (reference == null) {
      return CompassState(
        reading: r,
        turnedDeg: state.turnedDeg,
        referenceDeg: r.headingDeg,
      );
    }
    // The shortest way round, so 359 -> 1 is 2 degrees.
    final delta = ((r.headingDeg - reference + 540) % 360) - 180;
    final counted = delta.abs() >= noiseDegrees;
    return CompassState(
      reading: r,
      turnedDeg: counted ? state.turnedDeg + delta.abs() : state.turnedDeg,
      referenceDeg: counted ? r.headingDeg : reference,
    );
  }
}

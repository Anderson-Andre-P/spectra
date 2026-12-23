import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/usecases/watch_motion.dart';

sealed class GyroscopeEvent extends Equatable {
  const GyroscopeEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen is seen: listen to the gyroscope.
final class GyroscopeStarted extends GyroscopeEvent {
  const GyroscopeStarted();
}

/// The screen is covered or the app went to the background.
final class GyroscopePaused extends GyroscopeEvent {
  const GyroscopePaused();
}

/// "Repetir": forget the peak.
final class GyroscopeReset extends GyroscopeEvent {
  const GyroscopeReset();
}

final class GyroscopeState extends Equatable {
  const GyroscopeState({this.reading, this.peakRate = 0, this.failed = false});

  /// The latest rotation rate per axis in rad/s; `null` before the first.
  final GyroReading? reading;

  /// The fastest rotation seen, in rad/s.
  final double peakRate;

  /// The phone has no gyroscope.
  final bool failed;

  /// The phone was turned fast enough: [peakRate] reached
  /// [GyroscopeBloc.passRate].
  bool get passed => peakRate >= GyroscopeBloc.passRate;

  @override
  List<Object?> get props => [reading, peakRate, failed];
}

/// The gyroscope test: rad/s per axis while the phone is turned.
class GyroscopeBloc extends Bloc<GyroscopeEvent, GyroscopeState> {
  /// The rotation rate that passes the test, in rad/s (about 57 deg/s).
  static const passRate = 1.0;

  GyroscopeBloc(this._watch) : super(const GyroscopeState()) {
    on<GyroscopeEvent>(
      (event, emit) => switch (event) {
        GyroscopeStarted() => _onStarted(emit),
        GyroscopePaused() => Future<void>.value(),
        GyroscopeReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  final WatchGyroscope _watch;

  Future<void> _onReset(Emitter<GyroscopeState> emit) async {
    emit(GyroscopeState(reading: state.reading));
    await _onStarted(emit);
  }

  Future<void> _onStarted(Emitter<GyroscopeState> emit) => emit.forEach(
    _watch(),
    onData: (r) =>
        GyroscopeState(reading: r, peakRate: math.max(state.peakRate, r.rate)),
    onError: (_, _) => GyroscopeState(
      reading: state.reading,
      peakRate: state.peakRate,
      failed: true,
    ),
  );
}

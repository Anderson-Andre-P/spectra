import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/watch_test_sensors.dart';

/// Events shared by the three sensor tests.
sealed class SensorTestEvent extends Equatable {
  const SensorTestEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: listen to the sensor. The stream stops when the bloc
/// closes.
final class SensorTestStarted extends SensorTestEvent {
  const SensorTestStarted();
}

/// "Repetir": forget what was seen and listen again.
final class SensorTestReset extends SensorTestEvent {
  const SensorTestReset();
}

// ---- Light sensor -------------------------------------------------------

final class LightState extends Equatable {
  const LightState({
    this.lux,
    this.baseline,
    this.darkSeen = false,
    this.brightSeen = false,
    this.unavailable = false,
  });

  /// The latest reading; `null` before the first one.
  final double? lux;

  /// The first reading of the run.
  final double? baseline;

  /// The sensor was covered (the reading dropped).
  final bool darkSeen;

  /// The sensor saw a bright light after it had been covered.
  final bool brightSeen;

  /// No light sensor, or it cannot be read.
  final bool unavailable;

  bool get passed => darkSeen && brightSeen;

  /// The room is too dark for the test to ever see "bright".
  bool get needsMoreLight => (baseline ?? double.infinity) < LightBloc.dim;

  @override
  List<Object?> get props => [lux, baseline, darkSeen, brightSeen, unavailable];
}

/// The light sensor test: it passes once a dark reading (covered) and then a
/// bright one (uncovered, or pointed at a light) have been seen.
class LightBloc extends Bloc<SensorTestEvent, LightState> {
  LightBloc(this._watch) : super(const LightState()) {
    on<SensorTestEvent>(
      (event, emit) => switch (event) {
        SensorTestStarted() => _listen(emit),
        SensorTestReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  /// At or below this a reading is "dark" (lux).
  static const dark = 5.0;

  /// At or above this a reading is "bright" (lux).
  static const bright = 50.0;

  /// A room dimmer than this cannot show "bright" with the phone in hand.
  static const dim = 15.0;

  /// A reading this many times below the baseline is a cover too.
  static const coverRatio = 0.25;

  final WatchTestSensors _watch;

  Future<void> _onReset(Emitter<LightState> emit) async {
    emit(const LightState());
    await _listen(emit);
  }

  Future<void> _listen(Emitter<LightState> emit) => emit.forEach<SensorSample>(
    _watch(),
    onData: (s) {
      final lux = s.lux;
      if (lux == null) return state;
      final baseline = state.baseline ?? lux;
      final darkSeen =
          state.darkSeen || lux <= dark || lux <= baseline * coverRatio;
      return LightState(
        lux: lux,
        baseline: baseline,
        darkSeen: darkSeen,
        // The light that counts is the one after the cover.
        brightSeen: state.brightSeen || (darkSeen && lux >= bright),
      );
    },
    onError: (_, _) => LightState(
      lux: state.lux,
      baseline: state.baseline,
      darkSeen: state.darkSeen,
      brightSeen: state.brightSeen,
      unavailable: true,
    ),
  );
}

// ---- Proximity ------------------------------------------------------------

final class ProximityState extends Equatable {
  const ProximityState({
    this.near,
    this.nearSeen = false,
    this.farSeen = false,
    this.unavailable = false,
  });

  /// The latest reading is "near"; `null` before the first one.
  final bool? near;

  /// Something was held over the sensor.
  final bool nearSeen;

  /// It was taken away again after being near.
  final bool farSeen;
  final bool unavailable;

  bool get passed => nearSeen && farSeen;

  @override
  List<Object?> get props => [near, nearSeen, farSeen, unavailable];
}

/// The proximity test: it passes when the sensor reads near and then far.
class ProximityBloc extends Bloc<SensorTestEvent, ProximityState> {
  ProximityBloc(this._watch, this._range) : super(const ProximityState()) {
    on<SensorTestEvent>(
      (event, emit) => switch (event) {
        SensorTestStarted() => _listen(emit),
        SensorTestReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  /// The range assumed when the phone does not report one (cm).
  static const defaultRange = 5.0;

  final WatchTestSensors _watch;
  final ReadProximityRange _range;

  Future<void> _onReset(Emitter<ProximityState> emit) async {
    emit(const ProximityState());
    await _listen(emit);
  }

  Future<void> _listen(Emitter<ProximityState> emit) async {
    final range = await _range(const NoParams());
    final max = switch (range) {
      Success(:final value) when value != null && value > 0 => value,
      _ => null,
    };
    // Most sensors are binary (0 near, the range far): near is below it.
    if (max == null && range is ResultFailure) {
      emit(const ProximityState(unavailable: true));
      return;
    }
    final threshold = max ?? defaultRange;
    await emit.forEach<SensorSample>(
      _watch(),
      onData: (s) {
        final cm = s.proximityCm;
        if (cm == null) return state;
        final near = cm < threshold;
        return ProximityState(
          near: near,
          nearSeen: state.nearSeen || near,
          farSeen: state.farSeen || (!near && state.nearSeen),
        );
      },
      onError: (_, _) => ProximityState(
        near: state.near,
        nearSeen: state.nearSeen,
        farSeen: state.farSeen,
        unavailable: true,
      ),
    );
  }
}

// ---- Accelerometer ------------------------------------------------------

final class AccelerometerState extends Equatable {
  const AccelerometerState({
    this.acceleration,
    this.lows = const [double.infinity, double.infinity, double.infinity],
    this.highs = const [
      double.negativeInfinity,
      double.negativeInfinity,
      double.negativeInfinity,
    ],
    this.unavailable = false,
  });

  /// The latest x, y, z in m/s²; `null` before the first reading.
  final List<double>? acceleration;
  final List<double> lows;
  final List<double> highs;
  final bool unavailable;

  /// Whether [axis] (0 x, 1 y, 2 z) swung by at least
  /// [AccelerometerBloc.minSwing].
  bool moved(int axis) =>
      highs[axis] - lows[axis] >= AccelerometerBloc.minSwing;

  bool get passed => moved(0) && moved(1) && moved(2);

  @override
  List<Object?> get props => [acceleration, lows, highs, unavailable];
}

/// The accelerometer test: it passes when every axis has swung by
/// [minSwing] m/s² (the phone was tilted every way).
class AccelerometerBloc extends Bloc<SensorTestEvent, AccelerometerState> {
  AccelerometerBloc(this._watch) : super(const AccelerometerState()) {
    on<SensorTestEvent>(
      (event, emit) => switch (event) {
        SensorTestStarted() => _listen(emit),
        SensorTestReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  /// The smallest swing of an axis that counts as moved (m/s²).
  static const minSwing = 4.0;

  final WatchTestSensors _watch;

  Future<void> _onReset(Emitter<AccelerometerState> emit) async {
    emit(const AccelerometerState());
    await _listen(emit);
  }

  Future<void> _listen(Emitter<AccelerometerState> emit) =>
      emit.forEach<SensorSample>(
        _watch(),
        onData: (s) {
          final a = s.acceleration;
          if (a == null) return state;
          return AccelerometerState(
            acceleration: a,
            lows: [for (var i = 0; i < 3; i++) math.min(state.lows[i], a[i])],
            highs: [for (var i = 0; i < 3; i++) math.max(state.highs[i], a[i])],
          );
        },
        onError: (_, _) => AccelerometerState(
          acceleration: state.acceleration,
          lows: state.lows,
          highs: state.highs,
          unavailable: true,
        ),
      );
}

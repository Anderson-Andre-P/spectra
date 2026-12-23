import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/sensors_info.dart';
import '../domain/usecases/watch_sensors.dart';
import 'section_state.dart';

sealed class SensorsEvent extends Equatable {
  const SensorsEvent();

  @override
  List<Object?> get props => const [];
}

final class SensorsStarted extends SensorsEvent {
  const SensorsStarted();
}

final class SensorsPaused extends SensorsEvent {
  const SensorsPaused();
}

final class SensorsResumed extends SensorsEvent {
  const SensorsResumed();
}

final class _SensorsUpdated extends SensorsEvent {
  const _SensorsUpdated(this.readings);

  final SensorReadings readings;

  @override
  List<Object?> get props => [readings];
}

final class _SensorsFailed extends SensorsEvent {
  const _SensorsFailed();
}

final class SensorsState extends Equatable {
  const SensorsState({
    this.status = SectionStatus.loading,
    this.info,
    this.readings = const SensorReadings(),
    this.history = const {},
    this.failure,
  });

  final SectionStatus status;
  final SensorsInfo? info;
  final SensorReadings readings;

  /// The last [historyLimit] readings of each sensor (see
  /// [SensorReadings.magnitude]), oldest first, for a sparkline.
  final Map<String, List<double>> history;
  final Failure? failure;

  @override
  List<Object?> get props => [status, info, readings, history, failure];
}

/// Which sensors exist, plus their live values while the screen is seen.
class SensorsBloc extends Bloc<SensorsEvent, SensorsState> {
  /// Readings of each sensor kept for its sparkline.
  static const historyLimit = 24;

  SensorsBloc(this._readInfo, this._watch) : super(const SensorsState()) {
    on<SensorsStarted>(_onStarted);
    on<SensorsPaused>((_, _) => _unsubscribe());
    on<SensorsResumed>((_, _) => _subscribe());
    on<_SensorsUpdated>(_onUpdated);
    on<_SensorsFailed>(_onFailed);
  }

  final UseCase<SensorsInfo, NoParams> _readInfo;
  final WatchSensors _watch;
  StreamSubscription<SensorReadings>? _sub;

  Future<void> _onStarted(
    SensorsStarted event,
    Emitter<SensorsState> emit,
  ) async {
    final result = await _readInfo(const NoParams());
    switch (result) {
      case Success<SensorsInfo>(:final value):
        emit(SensorsState(status: SectionStatus.ready, info: value));
        _subscribe();
      case ResultFailure<SensorsInfo>(:final failure):
        emit(SensorsState(status: SectionStatus.failure, failure: failure));
    }
  }

  void _onUpdated(_SensorsUpdated event, Emitter<SensorsState> emit) {
    final history = {...state.history};
    for (final key in event.readings.values.keys) {
      final v = event.readings.magnitude(key);
      if (v == null || !v.isFinite) continue;
      final points = [...?history[key], v];
      history[key] = points.length <= historyLimit
          ? points
          : points.sublist(points.length - historyLimit);
    }
    emit(
      SensorsState(
        status: SectionStatus.ready,
        info: state.info,
        readings: event.readings,
        history: history,
      ),
    );
  }

  void _onFailed(_SensorsFailed event, Emitter<SensorsState> emit) {
    // The list of sensors is still good; only the live values are lost.
    _unsubscribe();
  }

  void _subscribe() {
    if (_sub != null || state.info == null) return;
    _sub = _watch().listen(
      (r) => add(_SensorsUpdated(r)),
      onError: (Object _) => add(const _SensorsFailed()),
    );
  }

  void _unsubscribe() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  Future<void> close() {
    _unsubscribe();
    return super.close();
  }
}

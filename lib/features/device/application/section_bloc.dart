import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import 'section_event.dart';
import 'section_state.dart';

export 'section_event.dart';
export 'section_state.dart';

/// Reads one section of the device and keeps it fresh while the screen is
/// seen. With an [interval] it polls; without, it reads once. [sample] picks
/// the number a chart plots from each reading, kept up to [historyLimit].
class SectionBloc<T> extends Bloc<SectionEvent, SectionState<T>> {
  SectionBloc(
    this._read, {
    this.interval,
    this.sample,
    this.lanes = const [],
    this.historyLimit = 30,
  }) : super(SectionState<T>()) {
    on<SectionStarted>(_onStarted);
    on<SectionTicked>((_, emit) => _fetch(emit), transformer: droppable());
    on<SectionPaused>((_, _) => _stop());
    on<SectionResumed>(_onResumed);
  }

  final UseCase<T, NoParams> _read;
  final Duration? interval;
  final double? Function(T data)? sample;
  final int historyLimit;

  /// Extra numbers kept in [SectionState.lanes], one list per sampler.
  final List<double? Function(T data)> lanes;
  Timer? _timer;

  Future<void> _onStarted(
    SectionStarted event,
    Emitter<SectionState<T>> emit,
  ) async {
    await _fetch(emit);
    _start();
  }

  Future<void> _onResumed(
    SectionResumed event,
    Emitter<SectionState<T>> emit,
  ) async {
    _start();
    await _fetch(emit);
  }

  Future<void> _fetch(Emitter<SectionState<T>> emit) async {
    final result = await _read(const NoParams());
    switch (result) {
      case Success<T>(:final value):
        final point = sample?.call(value);
        final history = point == null
            ? state.history
            : [...state.history, point].takeLast(historyLimit);
        emit(
          SectionState<T>(
            status: SectionStatus.ready,
            data: value,
            history: history,
            lanes: [
              for (final (i, pick) in lanes.indexed)
                [
                  ...(i < state.lanes.length ? state.lanes[i] : <double?>[]),
                  pick(value),
                ].takeLast(historyLimit),
            ],
            reads: state.reads + 1,
          ),
        );
      case ResultFailure<T>(:final failure):
        // A failed refresh keeps what is on screen; only a first read fails.
        if (state.data == null) {
          emit(
            SectionState<T>(status: SectionStatus.failure, failure: failure),
          );
        }
    }
  }

  void _start() {
    _timer?.cancel();
    final every = interval;
    if (every != null) {
      _timer = Timer.periodic(every, (_) => add(const SectionTicked()));
    }
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}

extension<E> on List<E> {
  List<E> takeLast(int n) => length <= n ? this : sublist(length - n);
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Only the latest event's handler runs: a new event cancels the one in
/// flight, and anything the cancelled handler would still emit is dropped.
EventTransformer<E> restartable<E>() =>
    (events, mapper) => _switchMap(events, mapper);

/// Waits until events stop for [wait], then handles only the last one,
/// cancelling a handler still in flight (search as you type).
EventTransformer<E> debounceRestartable<E>(Duration wait) =>
    (events, mapper) => _switchMap(_debounce(events, wait), mapper);

/// Ignores an event while the previous one is still being handled
/// (a refresh tick, a double-tapped submit).
EventTransformer<E> droppable<E>() =>
    (events, mapper) => _exhaustMap(events, mapper);

Stream<E> _debounce<E>(Stream<E> source, Duration wait) {
  Timer? timer;
  return source.transform(
    StreamTransformer<E, E>.fromHandlers(
      handleData: (event, sink) {
        timer?.cancel();
        timer = Timer(wait, () => sink.add(event));
      },
      handleDone: (sink) {
        timer?.cancel();
        sink.close();
      },
    ),
  );
}

Stream<T> _switchMap<E, T>(Stream<E> source, Stream<T> Function(E) mapper) {
  late final StreamController<T> out;
  StreamSubscription<E>? outer;
  StreamSubscription<T>? inner;
  var sourceDone = false;
  out = StreamController<T>(
    sync: true,
    onListen: () {
      outer = source.listen(
        (event) {
          inner?.cancel();
          inner = mapper(event).listen(
            out.add,
            onError: out.addError,
            onDone: () {
              inner = null;
              if (sourceDone) out.close();
            },
          );
        },
        onError: out.addError,
        onDone: () {
          sourceDone = true;
          if (inner == null) out.close();
        },
      );
    },
    onCancel: () async {
      await inner?.cancel();
      await outer?.cancel();
    },
  );
  return out.stream;
}

/// Like `asyncExpand`, but drops (instead of buffering) what arrives while
/// an inner stream is running.
Stream<T> _exhaustMap<E, T>(Stream<E> source, Stream<T> Function(E) mapper) {
  late final StreamController<T> out;
  StreamSubscription<E>? outer;
  StreamSubscription<T>? inner;
  var sourceDone = false;
  out = StreamController<T>(
    sync: true,
    onListen: () {
      outer = source.listen(
        (event) {
          if (inner != null) return;
          inner = mapper(event).listen(
            out.add,
            onError: out.addError,
            onDone: () {
              inner = null;
              if (sourceDone) out.close();
            },
          );
        },
        onError: out.addError,
        onDone: () {
          sourceDone = true;
          if (inner == null) out.close();
        },
      );
    },
    onCancel: () async {
      await inner?.cancel();
      await outer?.cancel();
    },
  );
  return out.stream;
}

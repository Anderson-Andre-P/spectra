import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/usecases/watch_motion.dart';

sealed class OrientationEvent extends Equatable {
  const OrientationEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen is seen: listen to how the phone is held.
final class OrientationStarted extends OrientationEvent {
  const OrientationStarted();
}

/// The screen is covered or the app went to the background.
final class OrientationPaused extends OrientationEvent {
  const OrientationPaused();
}

/// "Repetir": forget the orientations seen.
final class OrientationReset extends OrientationEvent {
  const OrientationReset();
}

final class OrientationState extends Equatable {
  const OrientationState({
    this.current,
    this.seen = const {},
    this.failed = false,
  });

  /// How the phone is held now; `null` before the first reading.
  final ScreenOrientation? current;

  /// Every orientation held since the start, [ScreenOrientation.flat] left
  /// out.
  final Set<ScreenOrientation> seen;

  /// The phone has no accelerometer.
  final bool failed;

  bool get sawPortrait =>
      seen.contains(ScreenOrientation.portrait) ||
      seen.contains(ScreenOrientation.reversePortrait);

  bool get sawLandscape =>
      seen.contains(ScreenOrientation.landscapeLeft) ||
      seen.contains(ScreenOrientation.landscapeRight);

  /// The phone was held upright and on its side.
  bool get passed => sawPortrait && sawLandscape;

  @override
  List<Object?> get props => [current, seen, failed];
}

/// The screen rotation test: which way up the phone is held.
class OrientationBloc extends Bloc<OrientationEvent, OrientationState> {
  OrientationBloc(this._watch) : super(const OrientationState()) {
    on<OrientationEvent>(
      (event, emit) => switch (event) {
        OrientationStarted() => _onStarted(emit),
        OrientationPaused() => Future<void>.value(),
        OrientationReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  final WatchOrientation _watch;

  Future<void> _onReset(Emitter<OrientationState> emit) async {
    emit(OrientationState(current: state.current));
    await _onStarted(emit);
  }

  Future<void> _onStarted(Emitter<OrientationState> emit) => emit.forEach(
    _watch(),
    onData: (o) => OrientationState(
      current: o,
      seen: o == ScreenOrientation.flat ? state.seen : {...state.seen, o},
    ),
    onError: (_, _) => OrientationState(
      current: state.current,
      seen: state.seen,
      failed: true,
    ),
  );
}

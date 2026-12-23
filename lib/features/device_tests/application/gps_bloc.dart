import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/usecases/watch_signals.dart';
import 'signal_access.dart';

sealed class GpsEvent extends Equatable {
  const GpsEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen is seen (opened or back to the front): read the permission
/// and, when granted, listen.
final class GpsStarted extends GpsEvent {
  const GpsStarted();
}

/// The screen is covered or the app went to the background: stop listening.
final class GpsPaused extends GpsEvent {
  const GpsPaused();
}

/// "Permitir" in the app's dialog: show the system prompt, then listen.
final class GpsPermissionAllowed extends GpsEvent {
  const GpsPermissionAllowed();
}

/// "Abrir configurações" after a permanent refusal.
final class GpsSettingsRequested extends GpsEvent {
  const GpsSettingsRequested();
}

final class GpsState extends Equatable {
  const GpsState({
    this.access = SignalAccess.checking,
    this.reading,
    this.failed = false,
  });

  final SignalAccess access;

  /// The latest reading; `null` before the first one.
  final GpsReading? reading;

  /// The GPS could not start (off, no receiver).
  final bool failed;

  /// Listening and no fix yet.
  bool get searching =>
      access == SignalAccess.granted && !failed && !(reading?.hasFix ?? false);

  /// The phone has a position.
  bool get passed => reading?.hasFix ?? false;

  @override
  List<Object?> get props => [access, reading, failed];
}

/// The GPS test: needs the location permission.
class GpsBloc extends Bloc<GpsEvent, GpsState> {
  GpsBloc(this._access, this._watch) : super(const GpsState()) {
    // A new event ends the stream of the one before (pause, restart).
    on<GpsEvent>(
      (event, emit) => switch (event) {
        GpsStarted() => _onStarted(emit),
        GpsPaused() => Future<void>.value(),
        GpsPermissionAllowed() => _onAllowed(emit),
        GpsSettingsRequested() => _access.openSettings(),
      },
      transformer: restartable(),
    );
  }

  final SignalAccessGate _access;
  final WatchGps _watch;

  Future<void> _onStarted(Emitter<GpsState> emit) async {
    final access = await _access.check();
    if (access != SignalAccess.granted) {
      return emit(GpsState(access: access));
    }
    await _listen(emit);
  }

  Future<void> _onAllowed(Emitter<GpsState> emit) async {
    final access = await _access.request();
    if (access != SignalAccess.granted) {
      return emit(GpsState(access: access));
    }
    await _listen(emit);
  }

  Future<void> _listen(Emitter<GpsState> emit) async {
    emit(GpsState(access: SignalAccess.granted, reading: state.reading));
    await emit.forEach<GpsReading>(
      _watch(),
      onData: (r) => GpsState(access: SignalAccess.granted, reading: r),
      onError: (_, _) => GpsState(
        access: SignalAccess.granted,
        reading: state.reading,
        failed: true,
      ),
    );
  }
}

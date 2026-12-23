import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/usecases/watch_signals.dart';
import 'signal_access.dart';

sealed class SimSignalEvent extends Equatable {
  const SimSignalEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen is seen: read the permission and, when granted, listen.
final class SimSignalStarted extends SimSignalEvent {
  const SimSignalStarted();
}

/// The screen is covered or the app went to the background.
final class SimSignalPaused extends SimSignalEvent {
  const SimSignalPaused();
}

/// "Permitir" in the app's dialog: show the system prompt, then listen.
final class SimSignalPermissionAllowed extends SimSignalEvent {
  const SimSignalPermissionAllowed();
}

/// "Abrir configurações" after a permanent refusal.
final class SimSignalSettingsRequested extends SimSignalEvent {
  const SimSignalSettingsRequested();
}

final class SimSignalState extends Equatable {
  const SimSignalState({
    this.access = SignalAccess.checking,
    this.sims,
    this.failed = false,
  });

  final SignalAccess access;

  /// One entry per SIM; empty without a SIM, `null` before the first read.
  final List<SimSignal>? sims;
  final bool failed;

  /// At least one SIM reports a signal.
  bool get passed => sims?.any((s) => s.dbm != null) ?? false;

  @override
  List<Object?> get props => [access, sims, failed];
}

/// The SIM signal test: needs the phone permission.
class SimSignalBloc extends Bloc<SimSignalEvent, SimSignalState> {
  SimSignalBloc(this._access, this._watch) : super(const SimSignalState()) {
    on<SimSignalEvent>(
      (event, emit) => switch (event) {
        SimSignalStarted() => _onStarted(emit),
        SimSignalPaused() => Future<void>.value(),
        SimSignalPermissionAllowed() => _onAllowed(emit),
        SimSignalSettingsRequested() => _access.openSettings(),
      },
      transformer: restartable(),
    );
  }

  final SignalAccessGate _access;
  final WatchSimSignals _watch;

  Future<void> _onStarted(Emitter<SimSignalState> emit) async {
    final access = await _access.check();
    if (access != SignalAccess.granted) {
      return emit(SimSignalState(access: access));
    }
    await _listen(emit);
  }

  Future<void> _onAllowed(Emitter<SimSignalState> emit) async {
    final access = await _access.request();
    if (access != SignalAccess.granted) {
      return emit(SimSignalState(access: access));
    }
    await _listen(emit);
  }

  Future<void> _listen(Emitter<SimSignalState> emit) async {
    emit(SimSignalState(access: SignalAccess.granted, sims: state.sims));
    await emit.forEach<List<SimSignal>>(
      _watch(),
      onData: (s) => SimSignalState(access: SignalAccess.granted, sims: s),
      onError: (_, _) => SimSignalState(
        access: SignalAccess.granted,
        sims: state.sims,
        failed: true,
      ),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/play_recording.dart';
import '../domain/usecases/record_audio.dart';
import 'signal_access.dart';

sealed class MicrophoneEvent extends Equatable {
  const MicrophoneEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: read where the microphone permission stands.
final class MicrophoneStarted extends MicrophoneEvent {
  const MicrophoneStarted();
}

/// "Gravar": record 3 s, then play them back.
final class MicrophoneRecordRequested extends MicrophoneEvent {
  const MicrophoneRecordRequested();
}

/// The person accepted the app's own dialog: show the system prompt.
final class MicrophoneAllowed extends MicrophoneEvent {
  const MicrophoneAllowed();
}

/// "Permitir" on a refused-for-good permission: open the app settings.
final class MicrophoneSettingsRequested extends MicrophoneEvent {
  const MicrophoneSettingsRequested();
}

/// "Repetir": drop the recording and start over.
final class MicrophoneReset extends MicrophoneEvent {
  const MicrophoneReset();
}

enum MicrophonePhase {
  idle,
  recording,

  /// Sound was heard: the recording plays back.
  playing,

  /// The recording played: the person says if they heard their voice.
  heard,

  /// Nothing above the minimum was captured: the test fails by itself.
  silent,
  unavailable,
}

final class MicrophoneState extends Equatable {
  const MicrophoneState({
    this.phase = MicrophonePhase.idle,
    this.access = SignalAccess.checking,
    this.levels = const [],
    this.peak = 0,
  });

  final MicrophonePhase phase;
  final SignalAccess access;

  /// The levels (0..1) of the recording so far.
  final List<double> levels;
  final double peak;

  /// How many seconds were recorded (a level every 100 ms).
  int get seconds => levels.length ~/ 10;

  MicrophoneState copyWith({
    MicrophonePhase? phase,
    SignalAccess? access,
    List<double>? levels,
    double? peak,
  }) => MicrophoneState(
    phase: phase ?? this.phase,
    access: access ?? this.access,
    levels: levels ?? this.levels,
    peak: peak ?? this.peak,
  );

  @override
  List<Object?> get props => [phase, access, levels, peak];
}

/// The microphone test: record 3 s, listen, and tell if the voice came back.
/// Silence ([minLevel] never reached) ends the test as failed on its own.
/// The recording is dropped when the bloc closes or the test restarts.
class MicrophoneBloc extends Bloc<MicrophoneEvent, MicrophoneState> {
  MicrophoneBloc(this._gate, this._record, this._play, this._discard)
    : super(const MicrophoneState()) {
    on<MicrophoneEvent>(
      (event, emit) => switch (event) {
        MicrophoneStarted() => _onStarted(emit),
        MicrophoneRecordRequested() => _onRecord(emit),
        MicrophoneAllowed() => _onAllowed(emit),
        MicrophoneSettingsRequested() => _gate.openSettings(),
        MicrophoneReset() => _onReset(emit),
      },
      // A new event cancels the recording in flight (and so discards it).
      transformer: restartable(),
    );
  }

  /// The loudest level that still counts as silence.
  static const minLevel = 0.05;

  final SignalAccessGate _gate;
  final RecordAudio _record;
  final PlayRecording _play;
  final DiscardRecording _discard;

  Future<void> _onStarted(Emitter<MicrophoneState> emit) async =>
      emit(state.copyWith(access: await _gate.check()));

  Future<void> _onAllowed(Emitter<MicrophoneState> emit) async {
    final access = await _gate.request();
    emit(state.copyWith(access: access));
    if (access == SignalAccess.granted) await _onRecord(emit);
  }

  Future<void> _onReset(Emitter<MicrophoneState> emit) async {
    await _discard(const NoParams());
    emit(MicrophoneState(access: await _gate.check()));
  }

  Future<void> _onRecord(Emitter<MicrophoneState> emit) async {
    final access = await _gate.check();
    if (access != SignalAccess.granted) {
      emit(MicrophoneState(access: access));
      return;
    }
    emit(
      const MicrophoneState(
        phase: MicrophonePhase.recording,
        access: SignalAccess.granted,
      ),
    );
    await emit.forEach<RecordingLevel>(
      _record(),
      onData: (l) => state.copyWith(
        levels: [...state.levels, l.level],
        peak: l.level > state.peak ? l.level : state.peak,
      ),
      onError: (e, _) => _afterError(e),
    );
    if (state.phase != MicrophonePhase.recording) return;
    if (state.peak < minLevel) {
      emit(state.copyWith(phase: MicrophonePhase.silent));
      return;
    }
    emit(state.copyWith(phase: MicrophonePhase.playing));
    final played = await _play(const NoParams());
    emit(
      played is Success
          ? state.copyWith(phase: MicrophonePhase.heard)
          : state.copyWith(phase: MicrophonePhase.unavailable),
    );
  }

  /// A recording the phone interrupted (the app was paused) starts over;
  /// a permission refused on the way reads as denied; the rest as
  /// unavailable.
  MicrophoneState _afterError(Object e) {
    final text = e.toString();
    if (text.contains('interrupted')) {
      return const MicrophoneState(access: SignalAccess.granted);
    }
    if (text.contains('permission')) {
      return const MicrophoneState(access: SignalAccess.denied);
    }
    return state.copyWith(phase: MicrophonePhase.unavailable);
  }

  @override
  Future<void> close() async {
    await _discard(const NoParams());
    return super.close();
  }
}

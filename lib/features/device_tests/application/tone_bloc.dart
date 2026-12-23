import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/run_output.dart';
import '../domain/usecases/watch_headphones.dart';

sealed class ToneEvent extends Equatable {
  const ToneEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: follow the headphones being plugged and unplugged.
final class ToneWatchStarted extends ToneEvent {
  const ToneWatchStarted();
}

/// The button: play the tone, or stop it.
final class TonePressed extends ToneEvent {
  const TonePressed();
}

final class ToneState extends Equatable {
  const ToneState({
    this.playing = false,
    this.headphones = false,
    this.unavailable = false,
  });

  final bool playing;

  /// Headphones are connected: they would take the sound, so the test waits.
  final bool headphones;

  /// The tone could not play.
  final bool unavailable;

  @override
  List<Object?> get props => [playing, headphones, unavailable];
}

/// The loudspeaker and call-speaker tests: a looping tone on [output],
/// stopped by the button, by headphones being plugged in and when the test
/// is left.
class ToneBloc extends Bloc<ToneEvent, ToneState> {
  ToneBloc(this.output, this._run, this._watchHeadphones)
    : super(const ToneState()) {
    on<ToneWatchStarted>(_onWatch, transformer: restartable());
    on<TonePressed>(_onPressed, transformer: droppable());
  }

  final ToneOutput output;
  final RunOutput _run;
  final WatchHeadphones _watchHeadphones;

  Future<void> _onWatch(ToneWatchStarted event, Emitter<ToneState> emit) async {
    await emit.forEach<bool>(
      _watchHeadphones(),
      onData: (connected) {
        // The tone would leave through the headphones: stop it.
        if (connected && state.playing) _run(const ToneStopped());
        return ToneState(
          playing: state.playing && !connected,
          headphones: connected,
          unavailable: state.unavailable,
        );
      },
      // No way to tell: the test runs as if there were none.
      onError: (_, _) =>
          ToneState(playing: state.playing, unavailable: state.unavailable),
    );
  }

  Future<void> _onPressed(TonePressed event, Emitter<ToneState> emit) async {
    if (state.headphones) return;
    final command = state.playing ? const ToneStopped() : ToneStarted(output);
    final result = await _run(command);
    emit(switch (result) {
      Success() => ToneState(playing: !state.playing, headphones: false),
      ResultFailure() => ToneState(
        headphones: state.headphones,
        unavailable: true,
      ),
    });
  }

  @override
  Future<void> close() async {
    if (state.playing) await _run(const ToneStopped());
    return super.close();
  }
}

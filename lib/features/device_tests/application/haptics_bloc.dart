import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../domain/entities/action_outcomes.dart';
import '../domain/usecases/test_actions_usecases.dart';

sealed class HapticsEvent extends Equatable {
  const HapticsEvent();

  @override
  List<Object?> get props => const [];
}

/// A button of the screen: play [effect].
final class HapticPlayed extends HapticsEvent {
  const HapticPlayed(this.effect);

  final HapticEffect effect;

  @override
  List<Object?> get props => [effect];
}

final class HapticsState extends Equatable {
  const HapticsState({this.last, this.played = const {}, this.failed = false});

  /// The effect played last.
  final HapticEffect? last;

  /// Every effect played since the start.
  final Set<HapticEffect> played;

  /// The last effect could not play (no vibrator).
  final bool failed;

  @override
  List<Object?> get props => [last, played, failed];
}

/// The haptics test: the person feels each effect and confirms. The result
/// is theirs to decide ([HapticsState.played] says what they tried).
class HapticsBloc extends Bloc<HapticsEvent, HapticsState> {
  HapticsBloc(this._play) : super(const HapticsState()) {
    // A tap while an effect plays is dropped: effects do not stack.
    on<HapticPlayed>(_onPlayed, transformer: droppable());
  }

  final PlayHaptic _play;

  Future<void> _onPlayed(HapticPlayed event, Emitter<HapticsState> emit) async {
    final result = await _play(event.effect);
    emit(switch (result) {
      Success() => HapticsState(
        last: event.effect,
        played: {...state.played, event.effect},
      ),
      ResultFailure() => HapticsState(
        last: event.effect,
        played: state.played,
        failed: true,
      ),
    });
  }
}

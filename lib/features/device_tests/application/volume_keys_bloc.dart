import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/watch_volume_keys.dart';

sealed class VolumeKeysEvent extends Equatable {
  const VolumeKeysEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened, or the app came back to the foreground (native
/// releases the keys while paused): capture the keys again.
final class VolumeKeysListened extends VolumeKeysEvent {
  const VolumeKeysListened();
}

/// "Repetir": forget the presses and listen again.
final class VolumeKeysReset extends VolumeKeysEvent {
  const VolumeKeysReset();
}

final class VolumeKeysState extends Equatable {
  const VolumeKeysState({
    this.upSeen = false,
    this.downSeen = false,
    this.unavailable = false,
  });

  final bool upSeen;
  final bool downSeen;

  /// The keys cannot be captured on this phone.
  final bool unavailable;

  bool get passed => upSeen && downSeen;

  @override
  List<Object?> get props => [upSeen, downSeen, unavailable];
}

/// The volume keys test: each key is marked when pressed; both pass it.
/// While listening, the keys do not change the volume; cancelling (the bloc
/// closing) gives them back.
class VolumeKeysBloc extends Bloc<VolumeKeysEvent, VolumeKeysState> {
  VolumeKeysBloc(this._watch) : super(const VolumeKeysState()) {
    on<VolumeKeysEvent>(
      (event, emit) => switch (event) {
        VolumeKeysListened() => _listen(emit),
        VolumeKeysReset() => _onReset(emit),
      },
      transformer: restartable(),
    );
  }

  final WatchVolumeKeys _watch;

  Future<void> _onReset(Emitter<VolumeKeysState> emit) async {
    emit(const VolumeKeysState());
    await _listen(emit);
  }

  Future<void> _listen(Emitter<VolumeKeysState> emit) =>
      emit.forEach<VolumeKey>(
        _watch(),
        onData: (key) => VolumeKeysState(
          upSeen: state.upSeen || key == VolumeKey.up,
          downSeen: state.downSeen || key == VolumeKey.down,
        ),
        onError: (_, _) => VolumeKeysState(
          upSeen: state.upSeen,
          downSeen: state.downSeen,
          unavailable: true,
        ),
      );
}

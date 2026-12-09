import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/usecases/read_background_history.dart';
import '../domain/usecases/set_background_history.dart';

sealed class BackgroundHistoryEvent extends Equatable {
  const BackgroundHistoryEvent();

  @override
  List<Object?> get props => const [];
}

/// Settings opened, or the app came back while it is open: read the switch
/// again, since the notification's "Parar" turns it off natively.
final class BackgroundHistoryRefreshed extends BackgroundHistoryEvent {
  const BackgroundHistoryRefreshed();
}

/// The user flipped the switch.
final class BackgroundHistoryToggled extends BackgroundHistoryEvent {
  const BackgroundHistoryToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class BackgroundHistoryState extends Equatable {
  const BackgroundHistoryState({this.enabled = false});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Runs events one at a time, in order, so a quick second flip or a refresh
/// never overlaps the write before it.
Stream<R> _sequential<E, R>(
  Stream<E> events,
  Stream<R> Function(E event) mapper,
) => events.asyncExpand(mapper);

/// The background-history switch. A flip shows at once and is then applied;
/// if the platform fails, the switch shows what the platform holds (a write
/// can half-succeed). A failed read shows off. Events run one at a time.
class BackgroundHistoryBloc
    extends Bloc<BackgroundHistoryEvent, BackgroundHistoryState> {
  BackgroundHistoryBloc({required this.read, required this.set})
    : super(const BackgroundHistoryState()) {
    // One handler for every event, so the transformer orders flips and
    // refreshes against each other, not only among themselves.
    on<BackgroundHistoryEvent>(
      (event, emit) => switch (event) {
        BackgroundHistoryRefreshed() => _onRefreshed(emit),
        BackgroundHistoryToggled() => _onToggled(event, emit),
      },
      transformer: _sequential,
    );
  }

  final ReadBackgroundHistory read;
  final SetBackgroundHistory set;

  Future<void> _onRefreshed(Emitter<BackgroundHistoryState> emit) async {
    final result = await read(const NoParams());
    emit(
      BackgroundHistoryState(
        enabled: switch (result) {
          Success(:final value) => value,
          ResultFailure() => false,
        },
      ),
    );
  }

  Future<void> _onToggled(
    BackgroundHistoryToggled event,
    Emitter<BackgroundHistoryState> emit,
  ) async {
    emit(BackgroundHistoryState(enabled: event.enabled));
    final result = await set(event.enabled);
    // The preference may be saved even when starting the service failed:
    // show the truth.
    if (result is ResultFailure<bool>) await _onRefreshed(emit);
  }
}

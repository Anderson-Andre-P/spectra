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

/// The background-history switch. A flip shows at once and is then applied;
/// if the platform refuses, the switch goes back. A failed read shows off.
class BackgroundHistoryBloc
    extends Bloc<BackgroundHistoryEvent, BackgroundHistoryState> {
  BackgroundHistoryBloc({required this.read, required this.set})
    : super(const BackgroundHistoryState()) {
    on<BackgroundHistoryRefreshed>(_onRefreshed);
    on<BackgroundHistoryToggled>(_onToggled);
  }

  final ReadBackgroundHistory read;
  final SetBackgroundHistory set;

  Future<void> _onRefreshed(
    BackgroundHistoryRefreshed event,
    Emitter<BackgroundHistoryState> emit,
  ) async {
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
    final before = state;
    emit(BackgroundHistoryState(enabled: event.enabled));
    final result = await set(event.enabled);
    if (result is ResultFailure<bool>) emit(before);
  }
}

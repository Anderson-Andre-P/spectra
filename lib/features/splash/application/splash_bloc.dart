import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_tokens.dart';

sealed class SplashEvent extends Equatable {
  const SplashEvent();

  @override
  List<Object?> get props => const [];
}

/// The splash appeared.
final class SplashStarted extends SplashEvent {
  const SplashStarted();
}

/// Whether the splash may be left.
final class SplashState extends Equatable {
  const SplashState({this.done = false});

  final bool done;

  @override
  List<Object?> get props => [done];
}

/// Holds the splash for [AppDurations.splash], then reports it is done.
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc({this.hold = AppDurations.splash}) : super(const SplashState()) {
    on<SplashStarted>(_onStarted);
  }

  final Duration hold;

  Future<void> _onStarted(
    SplashStarted event,
    Emitter<SplashState> emit,
  ) async {
    await Future<void>.delayed(hold);
    emit(const SplashState(done: true));
  }
}

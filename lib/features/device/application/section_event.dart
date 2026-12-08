import 'package:equatable/equatable.dart';

sealed class SectionEvent extends Equatable {
  const SectionEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: read now and, if it polls, start the timer.
final class SectionStarted extends SectionEvent {
  const SectionStarted();
}

/// The polling timer fired.
final class SectionTicked extends SectionEvent {
  const SectionTicked();
}

/// The screen stopped being seen: stop polling.
final class SectionPaused extends SectionEvent {
  const SectionPaused();
}

/// The screen is seen again: read at once and resume polling.
final class SectionResumed extends SectionEvent {
  const SectionResumed();
}

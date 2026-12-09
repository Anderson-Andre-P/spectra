import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/app_preferences.dart';
import '../domain/usecases/save_language.dart';
import '../domain/usecases/save_theme.dart';

sealed class PreferencesEvent extends Equatable {
  const PreferencesEvent();

  @override
  List<Object?> get props => const [];
}

/// The user picked a theme.
final class ThemeChanged extends PreferencesEvent {
  const ThemeChanged(this.choice);

  final ThemeChoice choice;

  @override
  List<Object?> get props => [choice];
}

/// The user picked a language.
final class LanguageChanged extends PreferencesEvent {
  const LanguageChanged(this.choice);

  final LanguageChoice choice;

  @override
  List<Object?> get props => [choice];
}

/// The preferences in effect.
final class PreferencesState extends Equatable {
  const PreferencesState(this.prefs);

  final AppPreferences prefs;

  @override
  List<Object?> get props => [prefs];
}

/// Holds the theme and language choices. A choice applies at once and is
/// then saved; a failed save keeps the choice for the session.
class PreferencesBloc extends Bloc<PreferencesEvent, PreferencesState> {
  PreferencesBloc({
    required AppPreferences initial,
    required this.saveTheme,
    required this.saveLanguage,
  }) : super(PreferencesState(initial)) {
    on<ThemeChanged>(_onTheme);
    on<LanguageChanged>(_onLanguage);
  }

  final SaveTheme saveTheme;
  final SaveLanguage saveLanguage;

  Future<void> _onTheme(
    ThemeChanged event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(
      PreferencesState(
        AppPreferences(theme: event.choice, language: state.prefs.language),
      ),
    );
    await saveTheme(event.choice);
  }

  Future<void> _onLanguage(
    LanguageChanged event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(
      PreferencesState(
        AppPreferences(theme: state.prefs.theme, language: event.choice),
      ),
    );
    await saveLanguage(event.choice);
  }
}

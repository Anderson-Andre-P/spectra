import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/settings/application/preferences_bloc.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';
import 'package:spectra/features/settings/domain/repositories/preferences_repository.dart';
import 'package:spectra/features/settings/domain/usecases/save_language.dart';
import 'package:spectra/features/settings/domain/usecases/save_theme.dart';

/// Records what is saved; [fail] makes every save throw.
class _Repo implements PreferencesRepository {
  _Repo({this.fail = false});

  final bool fail;
  final themes = <ThemeChoice>[];
  final languages = <LanguageChoice>[];

  @override
  AppPreferences read() => const AppPreferences();

  @override
  Future<void> saveTheme(ThemeChoice theme) async {
    if (fail) throw StateError('boom');
    themes.add(theme);
  }

  @override
  Future<void> saveLanguage(LanguageChoice language) async {
    if (fail) throw StateError('boom');
    languages.add(language);
  }
}

void main() {
  late _Repo repo;

  setUp(() => repo = _Repo());

  PreferencesBloc build() => PreferencesBloc(
    initial: const AppPreferences(),
    saveTheme: SaveTheme(repo),
    saveLanguage: SaveLanguage(repo),
  );

  blocTest<PreferencesBloc, PreferencesState>(
    'a theme choice is applied, then saved once',
    build: build,
    act: (b) => b.add(const ThemeChanged(ThemeChoice.dark)),
    expect: () => const [
      PreferencesState(AppPreferences(theme: ThemeChoice.dark)),
    ],
    verify: (_) => expect(repo.themes, [ThemeChoice.dark]),
  );

  blocTest<PreferencesBloc, PreferencesState>(
    'a language choice is applied, then saved once, keeping the theme',
    build: build,
    seed: () => const PreferencesState(AppPreferences(theme: ThemeChoice.dark)),
    act: (b) => b.add(const LanguageChanged(LanguageChoice.enUs)),
    expect: () => const [
      PreferencesState(
        AppPreferences(theme: ThemeChoice.dark, language: LanguageChoice.enUs),
      ),
    ],
    verify: (_) => expect(repo.languages, [LanguageChoice.enUs]),
  );

  blocTest<PreferencesBloc, PreferencesState>(
    'a failed save keeps the choice for the session',
    setUp: () => repo = _Repo(fail: true),
    build: build,
    act: (b) => b.add(const ThemeChanged(ThemeChoice.light)),
    expect: () => const [
      PreferencesState(AppPreferences(theme: ThemeChoice.light)),
    ],
  );
}

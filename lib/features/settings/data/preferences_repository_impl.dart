import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/app_preferences.dart';
import '../domain/repositories/preferences_repository.dart';

/// Keeps the choices in [SharedPreferences] as the enum `name`. A stored value
/// that no longer parses reads as the system choice.
final class PreferencesRepositoryImpl implements PreferencesRepository {
  const PreferencesRepositoryImpl(this._prefs);

  static const themeKey = 'prefs.theme';
  static const languageKey = 'prefs.language';

  final SharedPreferences _prefs;

  @override
  AppPreferences read() => AppPreferences(
    theme: _readEnum(themeKey, ThemeChoice.values, ThemeChoice.system),
    language: _readEnum(
      languageKey,
      LanguageChoice.values,
      LanguageChoice.system,
    ),
  );

  @override
  Future<void> saveTheme(ThemeChoice theme) =>
      _prefs.setString(themeKey, theme.name);

  @override
  Future<void> saveLanguage(LanguageChoice language) =>
      _prefs.setString(languageKey, language.name);

  T _readEnum<T extends Enum>(String key, List<T> values, T fallback) {
    final Object? raw = _prefs.get(key);
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }
}

import '../entities/app_preferences.dart';

/// Saved theme and language choices. [read] is synchronous because the store
/// is loaded before the app starts.
abstract interface class PreferencesRepository {
  AppPreferences read();

  Future<void> saveTheme(ThemeChoice theme);

  Future<void> saveLanguage(LanguageChoice language);
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/features/settings/data/preferences_repository_impl.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';

Future<PreferencesRepositoryImpl> _repo(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return PreferencesRepositoryImpl(await SharedPreferences.getInstance());
}

void main() {
  test('an empty store reads the defaults', () async {
    expect((await _repo({})).read(), const AppPreferences());
  });

  test('saved choices are read back', () async {
    final repo = await _repo({});
    await repo.saveTheme(ThemeChoice.dark);
    await repo.saveLanguage(LanguageChoice.es);
    expect(
      repo.read(),
      const AppPreferences(
        theme: ThemeChoice.dark,
        language: LanguageChoice.es,
      ),
    );
  });

  test(
    'values stored by another build fall back to the system choice',
    () async {
      final repo = await _repo({
        'prefs.theme': 'sepia',
        'prefs.language': 'klingon',
      });
      expect(repo.read(), const AppPreferences());
    },
  );

  test('a value of the wrong type falls back too', () async {
    final repo = await _repo({'prefs.theme': 3});
    expect(repo.read(), const AppPreferences());
  });
}

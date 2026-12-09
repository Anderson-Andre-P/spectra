import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';
import 'package:spectra/features/settings/domain/repositories/preferences_repository.dart';
import 'package:spectra/features/settings/domain/usecases/read_preferences.dart';
import 'package:spectra/features/settings/domain/usecases/save_language.dart';
import 'package:spectra/features/settings/domain/usecases/save_theme.dart';

class _Repo implements PreferencesRepository {
  _Repo({this.fail = false});

  final bool fail;
  AppPreferences stored = const AppPreferences();

  @override
  AppPreferences read() {
    if (fail) throw StateError('boom');
    return stored;
  }

  @override
  Future<void> saveTheme(ThemeChoice theme) async {
    if (fail) throw StateError('boom');
    stored = AppPreferences(theme: theme, language: stored.language);
  }

  @override
  Future<void> saveLanguage(LanguageChoice language) async {
    if (fail) throw StateError('boom');
    stored = AppPreferences(theme: stored.theme, language: language);
  }
}

void main() {
  test('ReadPreferences returns the stored choices', () {
    final repo = _Repo()
      ..stored = const AppPreferences(theme: ThemeChoice.dark);
    expect(
      ReadPreferences(repo)(const NoParams()),
      completion(const Success(AppPreferences(theme: ThemeChoice.dark))),
    );
  });

  test('SaveTheme and SaveLanguage store through the repository', () async {
    final repo = _Repo();
    expect(await SaveTheme(repo)(ThemeChoice.light), const Success<void>(null));
    expect(
      await SaveLanguage(repo)(LanguageChoice.es),
      const Success<void>(null),
    );
    expect(
      repo.stored,
      const AppPreferences(
        theme: ThemeChoice.light,
        language: LanguageChoice.es,
      ),
    );
  });

  test(
    'every usecase turns a repository throw into UnexpectedFailure',
    () async {
      final repo = _Repo(fail: true);
      expect(
        await ReadPreferences(repo)(const NoParams()),
        const ResultFailure<AppPreferences>(UnexpectedFailure()),
      );
      expect(
        await SaveTheme(repo)(ThemeChoice.dark),
        const ResultFailure<void>(UnexpectedFailure()),
      );
      expect(
        await SaveLanguage(repo)(LanguageChoice.enUs),
        const ResultFailure<void>(UnexpectedFailure()),
      );
    },
  );
}

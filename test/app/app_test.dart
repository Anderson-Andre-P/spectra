import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/app/app.dart';
import 'package:spectra/core/di/injection_container.dart';
import 'package:spectra/features/settings/application/preferences_bloc.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';
import 'package:spectra/features/settings/domain/usecases/save_language.dart';
import 'package:spectra/features/settings/domain/usecases/save_theme.dart';

import '../helpers/phone_screen.dart';

PreferencesBloc _bloc(AppPreferences initial) => PreferencesBloc(
  initial: initial,
  saveTheme: sl<SaveTheme>(),
  saveLanguage: sl<SaveLanguage>(),
);

GoRouter _router() => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => Builder(
        builder: (context) => Text(
          Theme.of(context).brightness.name,
          textDirection: TextDirection.ltr,
        ),
      ),
    ),
  ],
);

void main() {
  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    setupDependencies(await SharedPreferences.getInstance());
  });
  tearDown(() => sl.reset());

  test('maps theme choices to theme modes', () {
    expect(App.themeModeOf(ThemeChoice.system), ThemeMode.system);
    expect(App.themeModeOf(ThemeChoice.light), ThemeMode.light);
    expect(App.themeModeOf(ThemeChoice.dark), ThemeMode.dark);
  });

  test('maps language choices to locales, system to null', () {
    expect(App.localeOf(LanguageChoice.system), isNull);
    expect(App.localeOf(LanguageChoice.ptBr), const Locale('pt', 'BR'));
    expect(App.localeOf(LanguageChoice.enUs), const Locale('en', 'US'));
    expect(App.localeOf(LanguageChoice.es), const Locale('es'));
  });

  testWidgets('starts dark when the preference is dark', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => _bloc(const AppPreferences(theme: ThemeChoice.dark)),
        child: App(router: _router()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('dark'), findsOneWidget);
  });

  testWidgets('a theme change repaints the app at once', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => _bloc(const AppPreferences(theme: ThemeChoice.light)),
        child: App(router: _router()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('light'), findsOneWidget);

    tester
        .element(find.byType(App))
        .read<PreferencesBloc>()
        .add(const ThemeChanged(ThemeChoice.dark));
    await tester.pumpAndSettle();
    expect(find.text('dark'), findsOneWidget);
  });
}

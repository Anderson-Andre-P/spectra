import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/features/settings/application/preferences_bloc.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';
import 'package:spectra/features/settings/presentation/pages/settings_page.dart';
import 'package:spectra/features/settings/presentation/settings_strings_pt.dart';

import '../../../helpers/pump_app.dart';

class _MockBloc extends MockBloc<PreferencesEvent, PreferencesState>
    implements PreferencesBloc {}

const _s = SettingsStringsPt();

void main() {
  setUpAll(() => registerFallbackValue(const ThemeChanged(ThemeChoice.dark)));

  late _MockBloc bloc;
  late List<String> calls;

  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.state).thenReturn(const PreferencesState(AppPreferences()));
    calls = [];
  });

  Future<void> pump(WidgetTester tester, {bool dark = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      BlocProvider<PreferencesBloc>.value(
        value: bloc,
        child: SettingsPage(
          onBack: () => calls.add('back'),
          onOpenHelp: () => calls.add('help'),
          onOpenTerms: () => calls.add('terms'),
          onOpenPrivacy: () => calls.add('privacy'),
          onOpenAbout: () => calls.add('about'),
        ),
      ),
      dark: dark,
    );
  }

  testBothThemes('shows the appearance and help sections', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    expect(find.text(_s.title), findsOneWidget);
    expect(find.text(_s.appearance.toUpperCase()), findsOneWidget);
    expect(find.text(_s.helpAndInfo.toUpperCase()), findsOneWidget);
    expect(find.text(_s.themeDark), findsOneWidget);
    expect(find.text(_s.helpCenter), findsOneWidget);
  });

  testWidgets('tapping Escuro asks for the dark theme', (tester) async {
    await pump(tester);
    await tester.tap(find.text(_s.themeDark));
    verify(() => bloc.add(const ThemeChanged(ThemeChoice.dark))).called(1);
  });

  testWidgets('choosing English in the sheet changes the language and closes', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(_s.language));
    await tester.pumpAndSettle();
    expect(find.text('English (US)'), findsOneWidget);

    await tester.tap(find.text('English (US)'));
    await tester.pumpAndSettle();

    verify(() => bloc.add(const LanguageChanged(LanguageChoice.enUs)))
        .called(1);
    expect(find.text('English (US)'), findsNothing);
  });

  testWidgets('the language row shows the current language', (tester) async {
    when(() => bloc.state).thenReturn(
      const PreferencesState(AppPreferences(language: LanguageChoice.es)),
    );
    await pump(tester);
    expect(find.text('Español'), findsOneWidget);
  });

  testWidgets('the four rows and the back button call their callbacks', (
    tester,
  ) async {
    await pump(tester);
    for (final label in [_s.helpCenter, _s.terms, _s.privacy, _s.about]) {
      await tester.tap(find.text(label));
    }
    await tester.tap(find.byTooltip('Voltar'));
    expect(calls, ['help', 'terms', 'privacy', 'about', 'back']);
  });
}

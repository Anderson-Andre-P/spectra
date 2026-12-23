import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/features/device/application/tab_bloc.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/system_page.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'shows the six tabs and the one selected (${dark ? 'dark' : 'light'})',
      (tester) async {
        final provided = <SystemTab>[];
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            locale: const Locale('pt', 'BR'),
            supportedLocales: AppLanguage.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: BlocProvider(
              create: (_) => TabBloc(),
              child: SystemPage(
                provide: (tab, child) {
                  provided.add(tab);
                  return Center(child: Text('tab ${tab.name}'));
                },
                testsTab: (_) => const SizedBox.shrink(),
              ),
            ),
          ),
        );
        // The title is the selected tab's name, as designed.
        expect(
          find.text(const DeviceStringsPt().tabSystemInfo),
          findsNWidgets(2),
        );
        for (final tab in SystemTab.values.skip(1)) {
          expect(find.text(tab.label(const DeviceStringsPt())), findsOneWidget);
        }
        expect(find.text('tab system'), findsOneWidget);

        await tester.tap(find.text(const DeviceStringsPt().tabNetwork));
        await tester.pump();
        expect(find.text('tab network'), findsOneWidget);
        expect(find.text('tab system'), findsNothing);
        expect(find.text(const DeviceStringsPt().tabNetwork), findsNWidgets(2));
        expect(provided, contains(SystemTab.network));
      },
    );
  }

  testWidgets('the tests tab shows what the caller gives, inside provide', (
    tester,
  ) async {
    final provided = <SystemTab>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: BlocProvider(
          create: (_) => TabBloc()..add(TabSelected(SystemTab.tests.index)),
          child: SystemPage(
            // Only the tests tab keeps its child; the others need blocs.
            provide: (tab, child) {
              provided.add(tab);
              return tab == SystemTab.tests ? child : const SizedBox.shrink();
            },
            testsTab: (_) => const Text('the tests list'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('the tests list'), findsOneWidget);
    expect(provided.last, SystemTab.tests);
  });

  test('every tab but tests has its own content; tests comes from the '
      'caller', () {
    final own = SystemTab.values.where((t) => t != SystemTab.tests);
    expect(own.map((t) => t.content.runtimeType).toSet(), hasLength(5));
    expect(SystemTab.tests.content, isNull);
  });
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/constants/contact.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/settings/application/about_bloc.dart';
import 'package:spectra/features/settings/domain/entities/app_info.dart';
import 'package:spectra/features/settings/domain/repositories/app_info_repository.dart';
import 'package:spectra/features/settings/domain/usecases/read_app_info.dart';
import 'package:spectra/features/settings/presentation/pages/about_page.dart';

import '../../../helpers/pump_app.dart';

class _Repo implements AppInfoRepository {
  _Repo({this.fail = false});

  final bool fail;

  @override
  Future<AppInfo> read() async {
    if (fail) throw const UnavailableException('none');
    return const AppInfo(version: '1.0.0', build: '1');
  }
}

void main() {
  late List<String> calls;

  setUp(() => calls = []);

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    bool fail = false,
    Locale locale = const Locale('pt', 'BR'),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: BlocProvider(
          create: (_) =>
              AboutBloc(ReadAppInfo(_Repo(fail: fail)))
                ..add(const AboutStarted()),
          child: AboutPage(
            onBack: () => calls.add('back'),
            onOpenLicenses: () => calls.add('licenses'),
          ),
        ),
      ),
      dark: dark,
      locale: locale,
    );
    await tester.pumpAndSettle();
  }

  testBothThemes('shows the version and build from the platform', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    expect(find.text('Spectra v1.0.0'), findsOneWidget);
    expect(find.text('Build 1'), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);
    expect(find.text('Somente neste aparelho'), findsOneWidget);
    expect(find.text('Nenhum'), findsOneWidget);
    expect(find.text(Contact.owner), findsOneWidget);
  });

  testBothThemes('shows a dash for version and build when unavailable', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark, fail: true);
    expect(find.text('Spectra v—'), findsOneWidget);
    expect(find.text('Build —'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('the licenses row and the back button call back', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('about-licenses')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('about-licenses')));
    await tester.tap(find.byTooltip('Voltar'));
    expect(calls, ['licenses', 'back']);
  });

  testWidgets('is translated to English', (tester) async {
    await pump(tester, locale: const Locale('en', 'US'));
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Only on this device'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('survives text scale 2.0 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('about-licenses')),
        200,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

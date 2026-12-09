import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/constants/contact.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/features/settings/presentation/legal_strings_en.dart';
import 'package:spectra/features/settings/presentation/legal_strings_pt.dart';
import 'package:spectra/features/settings/presentation/pages/privacy_page.dart';
import 'package:spectra/features/settings/presentation/pages/terms_page.dart';

import '../../../helpers/pump_app.dart';

const _pt = LegalStringsPt();
const _en = LegalStringsEn();

void main() {
  late List<String> calls;

  setUp(() => calls = []);

  Future<void> pump(
    WidgetTester tester,
    Widget Function(VoidCallback back, VoidCallback help) page, {
    bool dark = false,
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
        child: page(() => calls.add('back'), () => calls.add('help')),
      ),
      dark: dark,
      locale: locale,
    );
  }

  Widget terms(VoidCallback b, VoidCallback h) =>
      TermsPage(onBack: b, onOpenHelp: h);
  Widget privacy(VoidCallback b, VoidCallback h) =>
      PrivacyPage(onBack: b, onOpenHelp: h);

  Future<void> scrollTo(WidgetTester tester, Finder f) =>
      tester.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable));

  testBothThemes('terms lists ten numbered sections in order', (
    tester,
    dark,
  ) async {
    await pump(tester, terms, dark: dark);
    expect(find.text(_pt.terms.title), findsOneWidget);
    expect(find.text(_pt.terms.meta), findsOneWidget);
    expect(_pt.terms.sections, hasLength(10));
    for (var i = 0; i < 10; i++) {
      final section = _pt.terms.sections[i];
      final title = find.text(section.title);
      await scrollTo(tester, title);
      expect(find.text((i + 1).toString().padLeft(2, '0')), findsOneWidget);
    }
  });

  testBothThemes('privacy names the owner and the e-mail', (
    tester,
    dark,
  ) async {
    await pump(tester, privacy, dark: dark);
    await scrollTo(tester, find.textContaining(Contact.owner));
    expect(find.textContaining(Contact.owner), findsWidgets);
    expect(find.textContaining(Contact.email), findsWidgets);
  });

  testWidgets('the questions card opens the help center', (tester) async {
    await pump(tester, terms);
    await scrollTo(tester, find.text(_pt.terms.questionsLink));
    await tester.ensureVisible(find.text(_pt.terms.questionsLink));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_pt.terms.questionsLink));
    expect(calls, ['help']);
  });

  testWidgets('back goes back', (tester) async {
    await pump(tester, privacy);
    await tester.tap(find.byIcon(Icons.arrow_back));
    expect(calls, ['back']);
  });

  testWidgets('the English locale shows English titles', (tester) async {
    await pump(tester, terms, locale: const Locale('en', 'US'));
    expect(find.text(_en.terms.title), findsOneWidget);
    expect(find.text(_pt.terms.title), findsNothing);
  });

  testBothThemes('both documents fit at text scale 2.0', (tester, dark) async {
    for (final page in [terms, privacy]) {
      await pump(tester, page, dark: dark, textScale: 2);
      final scroll = find.byType(Scrollable);
      for (var i = 0; i < 40; i++) {
        await tester.drag(scroll, const Offset(0, -600));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    }
  });

  testBothThemes('blue text and icons on the tint use the blue foreground', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pump(tester, terms, dark: dark);
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style!.color;
    expect(colorOf(_pt.terms.summaryTitle.toUpperCase()), c.primaryForeground);
    expect(
      tester
          .widget<Icon>(find.byIcon(_pt.terms.summary.first.icon).first)
          .color,
      c.primaryForeground,
    );
    await scrollTo(tester, find.text('01'));
    expect(colorOf('01'), c.primaryForeground);
  });
}

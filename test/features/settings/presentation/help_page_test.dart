import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/settings/application/help_bloc.dart';
import 'package:spectra/features/settings/presentation/help_strings_en.dart';
import 'package:spectra/features/settings/presentation/help_strings_pt.dart';
import 'package:spectra/features/settings/presentation/pages/help_page.dart';

import '../../../helpers/pump_app.dart';

const _pt = HelpStringsPt();
const _en = HelpStringsEn();

void main() {
  late List<String> calls;
  late bool launchResult;

  setUp(() {
    calls = [];
    launchResult = true;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    Locale locale = const Locale('pt', 'BR'),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final faq = (locale.languageCode == 'en' ? _en : _pt).faq;
    await pumpApp(
      tester,
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: BlocProvider(
          create: (_) => HelpBloc(faq),
          child: HelpPage(
            onBack: () => calls.add('back'),
            onEmail: () async {
              calls.add('email');
              return launchResult;
            },
            onOpenSite: () async {
              calls.add('site');
              return launchResult;
            },
          ),
        ),
      ),
      dark: dark,
      locale: locale,
    );
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder f, {
    double delta = 300,
  }) async {
    await tester.scrollUntilVisible(
      f,
      delta,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  testBothThemes('shows the heading, the search and every question', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    expect(find.text(_pt.title), findsOneWidget);
    expect(find.text(_pt.heading), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.text(_pt.expandAll), findsOneWidget);
    for (final item in _pt.faq) {
      final q = find.text(item.question);
      await scrollTo(tester, q);
      expect(q, findsOneWidget);
      expect(find.text(item.answer), findsNothing);
    }
    await scrollTo(tester, find.text(_pt.contactTitle));
    expect(find.text(_pt.contactTitle), findsOneWidget);
  });

  testBothThemes('tapping a question opens only it, and again closes it', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    final dash = _pt.faq.first;
    await tester.tap(find.text(dash.question));
    await tester.pumpAndSettle();
    expect(find.text(dash.answer), findsOneWidget);
    expect(find.text(_pt.faq[1].answer), findsNothing);
    await tester.tap(find.text(dash.question));
    await tester.pumpAndSettle();
    expect(find.text(dash.answer), findsNothing);
  });

  testWidgets('expand all opens everything and the label flips', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(_pt.expandAll));
    await tester.pumpAndSettle();
    expect(find.text(_pt.collapseAll), findsOneWidget);
    expect(find.text(_pt.faq.first.answer), findsOneWidget);
    await tester.tap(find.text(_pt.collapseAll));
    await tester.pumpAndSettle();
    expect(find.text(_pt.expandAll), findsOneWidget);
    expect(find.text(_pt.faq.first.answer), findsNothing);
  });

  testBothThemes('search ignores case and accents', (tester, dark) async {
    await pump(tester, dark: dark);
    await tester.enterText(
      find.byKey(const ValueKey('help-search')),
      'LOCALIZACAO',
    );
    await tester.pumpAndSettle();
    expect(find.text(_pt.faq[1].question), findsOneWidget);
    expect(find.text(_pt.faq.first.question), findsNothing);
  });

  testBothThemes('a search with no match shows the empty state', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    await tester.enterText(find.byKey(const ValueKey('help-search')), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text(_pt.emptyTitle), findsOneWidget);
    expect(find.text(_pt.expandAll), findsNothing);
    expect(find.text(_pt.faq.first.question), findsNothing);
  });

  testWidgets('the contact button and the link call their callbacks', (
    tester,
  ) async {
    await pump(tester);
    await scrollTo(tester, find.text(_pt.contactButton));
    await tester.tap(find.text(_pt.contactButton));
    await scrollTo(tester, find.text(_pt.linkedIn));
    await tester.tap(find.text(_pt.linkedIn));
    await tester.pump();
    expect(calls, ['email', 'site']);
    expect(find.text(_pt.cannotOpen), findsNothing);
  });

  testWidgets('a launch that fails shows the message', (tester) async {
    launchResult = false;
    await pump(tester);
    await scrollTo(tester, find.text(_pt.contactButton));
    await tester.tap(find.text(_pt.contactButton));
    await tester.pump();
    await tester.pump();
    expect(find.text(_pt.cannotOpen), findsOneWidget);
  });

  testWidgets('the back button calls onBack', (tester) async {
    await pump(tester);
    await tester.tap(find.byIcon(Icons.arrow_back));
    expect(calls, ['back']);
  });

  testWidgets('renders in English', (tester) async {
    await pump(tester, locale: const Locale('en', 'US'));
    expect(find.text(_en.heading), findsOneWidget);
    expect(find.text(_en.faq.first.question), findsOneWidget);
  });

  testBothThemes('question cards expose button and expanded state', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    final handle = tester.ensureSemantics();
    final question = _pt.faq.first.question;
    SemanticsNode node() => tester.getSemantics(
      find.ancestor(
        of: find.text(question),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.button == true,
        ),
      ),
    );
    expect(
      node(),
      matchesSemantics(
        label: question,
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    await tester.tap(find.text(question));
    await tester.pumpAndSettle();
    expect(
      node(),
      matchesSemantics(
        label: '$question\n${_pt.faq.first.answer}',
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testBothThemes('lays out at text scale 2.0 without overflow', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark, textScale: 2);
    await scrollTo(tester, find.text(_pt.expandAll));
    await tester.tap(find.text(_pt.expandAll));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text(_pt.contactButton));
    expect(tester.takeException(), isNull);
    final search = find.byKey(const ValueKey('help-search'));
    await scrollTo(tester, search, delta: -300);
    await tester.enterText(search, 'xyz');
    await tester.pumpAndSettle();
    expect(find.text(_pt.emptyTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

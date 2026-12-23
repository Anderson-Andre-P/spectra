import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_test_tokens.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_actions.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_header.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_stage_card.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_tile.dart';
import 'package:spectra/features/device_tests/presentation/widgets/tests_summary_hero.dart';

/// Pumps [child] as the app does: tokens sized for the screen by
/// `ScreenUtilPlusInit`, on a [size] phone at pixel ratio 1.
const _s = DeviceTestsStringsPt();

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  Size size = AppScreen.designSize,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The scale is global: put it back for the tests that follow.
  addTearDown(
    () => ScreenUtilPlus.configure(
      data: const MediaQueryData(size: AppScreen.designSize),
      designSize: AppScreen.designSize,
    ),
  );
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: AppScreen.designSize,
      minTextAdapt: true,
      builder: (_, _) => MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(body: SafeArea(child: child)),
          ),
        ),
      ),
    ),
  );
}

/// A running confirm test: the header, a stage card and the buttons.
Widget _confirmScreen({
  VoidCallback? onSkip,
  VoidCallback? onClose,
  VoidCallback? onPassed,
  VoidCallback? onFailed,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    TestHeader(
      title: 'Lanterna',
      closeLabel: 'Voltar',
      onClose: onClose ?? () {},
      skipLabel: _s.skip,
      onSkip: onSkip ?? () {},
    ),
    Expanded(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            const TestStageCard(
              visual: SizedBox.shrink(),
              visualHeight: 100,
              title: 'Lanterna ligada',
              instruction: 'Olhe para a parte de trás do celular.',
            ),
            SizedBox(height: AppSpacing.md),
            TestActions.confirm(
              question: 'A lanterna do celular acendeu?',
              failedLabel: _s.failed,
              passedLabel: _s.passed,
              onFailed: onFailed ?? () {},
              onPassed: onPassed ?? () {},
              lead: TestActionButton(
                label: 'Desligar',
                style: TestActionStyle.primary,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    ),
  ],
);

Widget _autoBar({VoidCallback? onRepeat, VoidCallback? onFailed}) =>
    TestActions.auto(
      failedLabel: _s.failed,
      repeatLabel: _s.retry,
      onFailed: onFailed ?? () {},
      onRepeat: onRepeat ?? () {},
    );

Widget _resultScreen({VoidCallback? onRepeat, VoidCallback? onNext}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    TestHeader(
      title: 'Microfone',
      closeLabel: 'Voltar',
      onClose: () {},
      skipLabel: _s.skip,
    ),
    Expanded(
      child: TestResultView(
        passed: false,
        title: 'Microfone falhou',
        body:
            'Nenhum som foi captado nos 3 segundos. Confira se nada '
            'cobre o microfone e tente de novo.',
        meta: 'Testado hoje às 14:35 · 9 de 16',
        repeatLabel: _s.retry,
        onRepeat: onRepeat ?? () {},
        nextLabel: _s.nextTest,
        onNext: onNext ?? () {},
      ),
    ),
  ],
);

Widget _tiles({VoidCallback? onTap}) => SingleChildScrollView(
  padding: EdgeInsets.all(AppSpacing.xl),
  child: Column(children: _tileList(onTap: onTap)),
);

List<Widget> _tileList({VoidCallback? onTap}) => [
  TestTile(
    title: 'Tela',
    badge: TestBadge.passed,
    badgeLabel: _s.passed,
    semanticsHint: 'Hoje, 14:32',
    onTap: onTap ?? () {},
  ),
  TestTile(
    title: 'Alto-falante de ligação',
    badge: TestBadge.failed,
    badgeLabel: _s.failed,
    onTap: () {},
  ),
  TestTile(
    title: 'Microfone',
    badge: TestBadge.notTested,
    badgeLabel: _s.testPill,
    onTap: () {},
  ),
  TestTile(
    title: 'Digital',
    badge: TestBadge.unavailable,
    badgeLabel: _s.unavailable,
    semanticsHint: _s.unavailableDetail,
  ),
];

Finder _tile(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TestTile));

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    final c = dark ? AppColors.dark : AppColors.light;

    testWidgets('a running confirm test renders ($mode)', (tester) async {
      await _pump(tester, _confirmScreen(), dark: dark);
      for (final text in [
        'Lanterna',
        _s.skip,
        'Lanterna ligada',
        'Olhe para a parte de trás do celular.',
        'Desligar',
        'A lanterna do celular acendeu?',
        _s.failed,
        _s.passed,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(
        tester.widget<Text>(find.text(_s.passed)).style?.color,
        c.primaryForeground,
      );
      expect(tester.widget<Text>(find.text(_s.failed)).style?.color, c.danger);
      expect(
        tester.widget<Text>(find.text('Desligar')).style?.color,
        c.onPrimary,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the stage card shows the state and the instruction '
        '($mode)', (tester) async {
      await _pump(tester, _confirmScreen(), dark: dark);
      final card = tester.getRect(find.byType(TestStageCard));
      final visual = tester.getRect(find.byKey(TestStageCard.visualKey));
      expect(visual.height, 100);
      expect(visual.top, card.top + AppTestSizes.stagePadding);
      final state = tester.getRect(find.text('Lanterna ligada'));
      expect(state.top - visual.bottom, 14);
      expect(
        tester.widget<Text>(find.text('Lanterna ligada')).style?.color,
        c.textPrimary,
      );
    });

    testWidgets('an auto test offers Repetir then Falhou ($mode)', (
      tester,
    ) async {
      await _pump(tester, _autoBar(), dark: dark);
      final fail = tester.getCenter(find.text(_s.failed));
      final repeat = tester.getCenter(find.text(_s.retry));
      expect(repeat.dx, lessThan(fail.dx));
      expect(tester.widget<Text>(find.text(_s.failed)).style?.color, c.danger);
    });

    testWidgets('a result renders ($mode)', (tester) async {
      await _pump(tester, _resultScreen(), dark: dark);
      expect(find.text('Microfone falhou'), findsOneWidget);
      expect(find.text('Testado hoje às 14:35 · 9 de 16'), findsOneWidget);
      expect(find.text(_s.nextTest), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
      // The result frames hide "Pular".
      expect(find.text(_s.skip), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the tile pills follow the result ($mode)', (tester) async {
      await _pump(tester, _tiles(), dark: dark);
      Color? pillText(String label) =>
          tester.widget<Text>(find.text(label)).style?.color;
      expect(pillText(_s.passed), c.success);
      expect(pillText(_s.failed), c.danger);
      expect(pillText(_s.testPill), c.primaryForeground);
      expect(pillText(_s.unavailable), c.textSecondary);
    });

    testWidgets('a detection card turns green once detected ($mode)', (
      tester,
    ) async {
      await _pump(
        tester,
        const TestDetectRow(
          cards: [
            TestDetectCard(
              name: 'Perto',
              stateLabel: 'Detectado',
              detected: true,
            ),
            TestDetectCard(
              name: 'Longe',
              stateLabel: 'Aguardando…',
              detected: false,
            ),
          ],
        ),
        dark: dark,
      );
      expect(
        tester.widget<Text>(find.text('Detectado')).style?.color,
        c.accents.emerald.solid,
      );
      expect(
        tester.widget<Text>(find.text('Aguardando…')).style?.color,
        c.textMuted,
      );
    });

    testWidgets('the summary hero shows the progress ($mode)', (tester) async {
      await _pump(
        tester,
        Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: TestsSummaryHero(
            overline: 'Testes interativos',
            headline: '6 de 23 passaram',
            progress: .25,
            runAllLabel: _s.testAll,
            onRunAll: () {},
          ),
        ),
        dark: dark,
      );
      expect(find.text('TESTES INTERATIVOS'), findsOneWidget);
      expect(find.text('6 de 23 passaram'), findsOneWidget);
      final bar = tester.widget<FractionallySizedBox>(
        find.byKey(TestsSummaryHero.progressKey),
      );
      expect(bar.widthFactor, .25);
    });
  }

  group('sizes match the design', () {
    testWidgets('header 60, buttons 52, tile at least 76', (tester) async {
      await _pump(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestHeader(
              title: 'Lanterna',
              closeLabel: 'Voltar',
              onClose: () {},
              skipLabel: _s.skip,
              onSkip: () {},
            ),
            Padding(padding: EdgeInsets.all(AppSpacing.xl), child: _autoBar()),
            Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: [
                  Expanded(
                    child: TestTile(
                      title: 'Tela',
                      badge: TestBadge.passed,
                      badgeLabel: _s.passed,
                      onTap: () {},
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ],
        ),
      );
      expect(tester.getSize(find.byType(TestHeader)).height, 60);
      final row = tester.getRect(find.byKey(TestActionRow.rowKey));
      expect(row.height, 52);
      expect(row.left, 20);
      expect(row.width, 350);
      final tile = tester.getRect(find.byType(TestTile));
      expect(tile.height, greaterThanOrEqualTo(76));
    });

    testWidgets('the result buttons are 52 tall at 390', (tester) async {
      await _pump(tester, _resultScreen());
      final next = find
          .ancestor(
            of: find.text(_s.nextTest),
            matching: find.byType(TestActionButton),
          )
          .first;
      expect(tester.getSize(next).height, 52);
    });

    testWidgets('the buttons keep one height when large text wraps one', (
      tester,
    ) async {
      await _pump(
        tester,
        Align(alignment: Alignment.bottomCenter, child: _autoBar()),
        size: const Size(360, 640),
        textScale: 2,
      );
      final heights = [
        for (final label in [_s.retry, _s.failed])
          tester
              .getSize(
                find
                    .ancestor(
                      of: find.text(label),
                      matching: find.byType(TestActionButton),
                    )
                    .first,
              )
              .height,
      ];
      expect(heights[0], heights[1]);
    });
  });

  group('taps', () {
    testWidgets('each action calls its callback', (tester) async {
      final taps = <String>[];
      await _pump(
        tester,
        _confirmScreen(
          onSkip: () => taps.add('skip'),
          onClose: () => taps.add('close'),
          onPassed: () => taps.add('passed'),
          onFailed: () => taps.add('failed'),
        ),
      );
      await tester.tap(find.text(_s.skip));
      await tester.tap(find.byKey(TestHeader.closeKey));
      await tester.tap(find.text(_s.passed));
      await tester.tap(find.text(_s.failed));
      expect(taps, ['skip', 'close', 'passed', 'failed']);

      taps.clear();
      await _pump(
        tester,
        _autoBar(
          onRepeat: () => taps.add('repeat'),
          onFailed: () => taps.add('failed'),
        ),
      );
      await tester.tap(find.text(_s.retry));
      await tester.tap(find.text(_s.failed));
      expect(taps, ['repeat', 'failed']);

      taps.clear();
      await _pump(
        tester,
        _resultScreen(
          onRepeat: () => taps.add('repeat'),
          onNext: () => taps.add('next'),
        ),
      );
      await tester.tap(find.text(_s.retry));
      await tester.tap(find.text(_s.nextTest));
      expect(taps, ['repeat', 'next']);
    });

    testWidgets('an available tile opens; an unavailable one does not', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, _tiles(onTap: () => taps++));
      await tester.tap(find.text('Tela'));
      expect(taps, 1);
      // The unavailable tile fades.
      expect(
        find.descendant(of: _tile('Digital'), matching: find.byType(Opacity)),
        findsOneWidget,
      );
    });

    testWidgets('a disabled button is disabled to a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            TestActionButton(
              label: 'Tocar',
              style: TestActionStyle.primary,
              onPressed: null,
            ),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.byType(TestActionButton)),
        matchesSemantics(
          label: 'Tocar',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });
  });

  group('accessibility', () {
    testWidgets('a tile says its status and hint, an unavailable one has '
        'no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _tiles());
      expect(
        tester.getSemantics(_tile('Digital')),
        matchesSemantics(
          label: 'Digital\n${_s.unavailable}',
          hint: _s.unavailableDetail,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      expect(
        tester.getSemantics(_tile('Tela')),
        matchesSemantics(
          label: 'Tela\n${_s.passed}',
          hint: 'Hoje, 14:32',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the back button is read out', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _confirmScreen());
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('every button is a 44 tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _confirmScreen());
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await _pump(tester, _resultScreen());
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await _pump(tester, _tiles());
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    for (final dark in [false, true]) {
      testWidgets('text scale 2 on a 360 x 640 phone does not overflow '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        for (final screen in [
          _confirmScreen(),
          Column(children: [const Spacer(), _autoBar()]),
          _resultScreen(),
          _tiles(),
        ]) {
          await _pump(
            tester,
            screen,
            dark: dark,
            size: const Size(360, 640),
            textScale: 2,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  });
}

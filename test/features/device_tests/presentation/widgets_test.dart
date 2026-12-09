import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/test_icons.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_actions.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_header.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_hero.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_badge.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_row.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_steps.dart';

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

/// A running confirm test laid out like frame 41.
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
      closeLabel: _s.close,
      onClose: onClose ?? () {},
      skipLabel: _s.skip,
      onSkip: onSkip ?? () {},
    ),
    const Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            TestHero(
              icon: Icons.flashlight_on,
              tone: AppTone.primary,
              solid: true,
              title: 'Lanterna ligada',
              caption: 'Toque no botão para desligar e ligar de novo',
            ),
            TestSteps(
              steps: [
                ('Conecte o carregador', TestStepState.done),
                ('Desconecte o carregador', TestStepState.current),
                ('Descubra o sensor', TestStepState.pending),
              ],
              doneLabel: 'concluído',
              currentLabel: 'agora',
            ),
          ],
        ),
      ),
    ),
    TestActions.confirm(
      question: 'A lanterna do celular acendeu?',
      failedLabel: _s.failed,
      passedLabel: _s.passed,
      onFailed: onFailed ?? () {},
      onPassed: onPassed ?? () {},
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
      closeLabel: _s.close,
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

Widget _rows({VoidCallback? onTap}) =>
    ListView(children: _rowList(onTap: onTap));

List<Widget> _rowList({VoidCallback? onTap}) => [
  TestRow(
    icon: Icons.smartphone,
    title: 'Tela',
    subtitle: 'Hoje, 14:32',
    badge: TestBadge.passed,
    badgeLabel: _s.passed,
    onTap: onTap ?? () {},
  ),
  TestRow(
    icon: Icons.phone_in_talk,
    title: 'Alto-falante de chamada',
    subtitle: 'Hoje, 14:35',
    badge: TestBadge.failed,
    badgeLabel: _s.failed,
    onTap: () {},
  ),
  TestRow(
    icon: Icons.mic,
    title: 'Microfone',
    subtitle: 'Ainda não testado',
    badge: TestBadge.notTested,
    badgeLabel: _s.notTested,
    onTap: () {},
  ),
  TestRow(
    icon: Icons.fingerprint,
    title: 'Digital',
    subtitle: _s.unavailableDetail,
    badge: TestBadge.unavailable,
    badgeLabel: _s.unavailable,
  ),
];

Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TestRow));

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
        'Toque no botão para desligar e ligar de novo',
        'Conecte o carregador',
        'A lanterna do celular acendeu?',
        _s.failed,
        _s.passed,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      final pass = tester.widget<Text>(find.text(_s.passed));
      expect(pass.style?.color, c.onPrimary);
      final fail = tester.widget<Text>(find.text(_s.failed));
      expect(fail.style?.color, c.danger);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an auto test offers Falhou then Repetir ($mode)', (
      tester,
    ) async {
      await _pump(tester, _autoBar(), dark: dark);
      final fail = tester.getCenter(find.text(_s.failed));
      final repeat = tester.getCenter(find.text(_s.retry));
      expect(fail.dx, lessThan(repeat.dx));
      expect(tester.widget<Text>(find.text(_s.failed)).style?.color, c.danger);
      expect(
        tester.widget<Text>(find.text(_s.retry)).style?.color,
        c.primaryForeground,
      );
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

    testWidgets('the badges follow the result ($mode)', (tester) async {
      await _pump(tester, _rows(), dark: dark);
      void expectBadge(String label, Color bg, Color fg) {
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect((box.decoration as BoxDecoration).color, bg, reason: label);
        expect(tester.widget<Text>(find.text(label)).style?.color, fg);
      }

      expectBadge(_s.passed, c.successSubtle, c.success);
      expectBadge(_s.failed, c.dangerSubtle, c.danger);
      expectBadge(_s.notTested, c.border, c.textMuted);
      expectBadge(_s.unavailable, c.border, c.textMuted);
    });
  }

  group('sizes match the frames', () {
    testWidgets('header 60, action bar 76, row 60, hero 140', (tester) async {
      await _pump(
        tester,
        Column(
          children: [
            TestHeader(
              title: 'Tela',
              closeLabel: _s.close,
              onClose: () {},
              skipLabel: _s.skip,
              onSkip: () {},
            ),
            _autoBar(),
            TestRow(
              icon: Icons.smartphone,
              title: 'Tela',
              subtitle: 'Hoje, 14:32',
              badge: TestBadge.passed,
              badgeLabel: _s.passed,
              onTap: () {},
            ),
            const TestHero(
              icon: Icons.bluetooth,
              tone: AppTone.neutral,
              title: 'Bluetooth desligado',
            ),
          ],
        ),
      );
      expect(tester.getSize(find.byType(TestHeader)).height, 60);
      expect(tester.getSize(find.byKey(TestActionBar.barKey)).height, 76);
      expect(tester.getSize(find.byType(TestRow)).height, 60);
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(TestHero),
                matching: find.byType(AppIconBox),
              ),
            )
            .width,
        140,
      );
      // The buttons: 40 round close, 52 tall actions in the 24 margins.
      final close = find.byKey(TestHeader.closeKey);
      expect(
        tester.getSize(
          find.descendant(of: close, matching: find.byType(SizedBox)).first,
        ),
        const Size(40, 40),
      );
      final fail = find.ancestor(
        of: find.text(_s.failed),
        matching: find.byType(TestActionButton),
      );
      expect(tester.getRect(fail), const Rect.fromLTWH(24, 72, 165, 52));
    });

    testWidgets('a result circle is 120 and the steps marks 24', (
      tester,
    ) async {
      await _pump(tester, _resultScreen());
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(TestResultView),
                matching: find.byType(AppIconBox),
              ),
            )
            .width,
        120,
      );
      await _pump(
        tester,
        const TestSteps(
          steps: [('A', TestStepState.done)],
          doneLabel: 'concluído',
          currentLabel: 'agora',
        ),
      );
      expect(
        tester.getSize(find.byIcon(Icons.check)).width,
        AppSizes.testStepCheck,
      );
    });
  });

  testWidgets('"Próximo teste" and "Concluir" stay on one line at 390', (
    tester,
  ) async {
    // Real glyph widths: the default test font draws every glyph a square.
    await tester.runAsync(() async {
      final inter = FontLoader('Inter');
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
      }
      await inter.load();
    });
    for (final next in [_s.nextTest, _s.finish]) {
      await _pump(
        tester,
        TestActionBar(
          buttons: [
            TestActionButton(
              label: _s.retry,
              icon: Icons.sync,
              style: TestActionStyle.outline,
              onPressed: () {},
            ),
            TestActionButton(
              label: next,
              icon: Icons.chevron_right,
              style: TestActionStyle.primary,
              onPressed: () {},
            ),
          ],
        ),
      );
      final line = tester.getSize(find.text(_s.retry)).height;
      expect(tester.getSize(find.text(next)).height, line, reason: next);
      expect(tester.getSize(find.byKey(TestActionBar.barKey)).height, 76);
    }
  });

  testWidgets('the buttons keep one height when large text wraps one', (
    tester,
  ) async {
    await _pump(
      tester,
      Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TestActionBar(
            buttons: [
              TestActionButton(
                label: _s.retry,
                icon: Icons.sync,
                style: TestActionStyle.outline,
                onPressed: () {},
              ),
              TestActionButton(
                label: _s.nextTest,
                icon: Icons.chevron_right,
                style: TestActionStyle.primary,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
      size: const Size(360, 640),
      textScale: 2,
    );
    final buttons = find.byType(TestActionButton);
    final a = tester.getRect(buttons.at(0));
    final b = tester.getRect(buttons.at(1));
    // The long label wraps, so this checks the stretch, not two equal
    // one-line buttons.
    expect(b.height, greaterThan(AppSizes.buttonLg));
    expect(a.top, b.top);
    expect(a.bottom, b.bottom);
    expect(tester.takeException(), isNull);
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

    testWidgets('an available row opens; an unavailable one does not', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, _rows(onTap: () => taps++));
      await tester.tap(find.text('Tela'));
      expect(taps, 1);
      // No chevron on the unavailable row, and it fades.
      expect(
        find.descendant(
          of: _row('Digital'),
          matching: find.byIcon(Icons.chevron_right),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: _row('Digital'), matching: find.byType(Opacity)),
        findsOneWidget,
      );
    });
  });

  group('accessibility', () {
    testWidgets('an unavailable row says so and has no tap action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _rows());
      expect(
        tester.getSemantics(_row('Digital')),
        matchesSemantics(
          label: 'Digital\n${_s.unavailableDetail}\n${_s.unavailable}',
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      expect(
        tester.getSemantics(_row('Tela')),
        matchesSemantics(
          label: 'Tela\nHoje, 14:32\n${_s.passed}',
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

    testWidgets('the close button and the steps are read out', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _confirmScreen());
      expect(find.bySemanticsLabel(_s.close), findsOneWidget);
      expect(
        find.bySemanticsLabel('Conecte o carregador, concluído'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Desconecte o carregador, agora'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('every button is a 44 tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _confirmScreen());
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await _pump(tester, _resultScreen());
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await _pump(tester, _rows());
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
          _rows(),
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

  testWidgets('at text scale 2 the badge shrinks inside a list card', (
    tester,
  ) async {
    // The tests list insets its rows by the 24 margin and the card's 2.
    await _pump(
      tester,
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.x2l + AppSizes.testCardInset,
        ),
        // Every row built: a ListView would skip the tall ones below.
        child: SingleChildScrollView(child: Column(children: _rowList())),
      ),
      size: const Size(360, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  test('every test has an icon', () {
    final icons = {for (final t in DeviceTest.values) t: testIcon(t)};
    expect(icons, hasLength(DeviceTest.values.length));
    expect(testIcon(DeviceTest.fingerprint), Icons.fingerprint);
    expect(testIcon(DeviceTest.volumeDown), Icons.volume_down);
  });

  testWidgets('a result badge alone shows its label', (tester) async {
    await _pump(
      tester,
      TestResultBadge(badge: TestBadge.passed, label: _s.passed),
    );
    expect(find.text(_s.passed), findsOneWidget);
  });
}

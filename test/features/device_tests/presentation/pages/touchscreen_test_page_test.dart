import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/features/device_tests/application/touch_grid_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/touchscreen_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_scaffold.dart';

import 'test_page_harness.dart';

const _s = DeviceTestsStringsPt();

Future<(FakeTestResults, TestPageCalls)> _pump(
  WidgetTester tester, {
  bool dark = false,
  double textScale = 1,
  TouchGridBloc? grid,
}) => pumpTestPage(
  tester,
  test: DeviceTest.touchscreen,
  dark: dark,
  textScale: textScale,
  providers: [
    BlocProvider<TouchGridBloc>(create: (_) => grid ?? TouchGridBloc()),
  ],
  page: (calls) => TouchscreenTestPage(
    onLeave: calls.left.add,
    onClose: () => calls.closed++,
  ),
);

Rect _grid(WidgetTester tester) =>
    tester.getRect(find.byKey(TouchscreenTestPage.gridKey));

/// Drags one finger along the middle of [row], edge to edge.
Future<void> _swipeRow(WidgetTester tester, int row) async {
  final grid = _grid(tester);
  final y = grid.top + (row + .5) * grid.height / 8;
  final gesture = await tester.startGesture(Offset(grid.left + 2, y));
  await gesture.moveTo(Offset(grid.right - 2, y));
  await gesture.up();
  await tester.pump();
}

List<Color?> _fills(WidgetTester tester) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byKey(TouchscreenTestPage.gridKey),
      matching: find.byType(DecoratedBox),
    ),
  ))
    (box.decoration as BoxDecoration).color,
];

void main() {
  for (final dark in [false, true]) {
    testWidgets('renders frame 39 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark);
      final colors = dark ? AppColors.dark : AppColors.light;
      expect(find.text(_s.name(DeviceTest.touchscreen)), findsOneWidget);
      expect(find.text(_s.instruction(DeviceTest.touchscreen)), findsOneWidget);
      expect(find.text('0 de 48 áreas tocadas'), findsOneWidget);
      expect(find.text(_s.failed), findsOneWidget);
      expect(find.text(_s.retry), findsOneWidget);
      final fills = _fills(tester);
      expect(fills, hasLength(48));
      expect(fills.toSet(), {colors.card});
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('lays out like frame 39: 48 tall cells 7 apart, 342 wide, '
      'the caption 16 below, centred in the live area', (tester) async {
    await _pump(tester);
    final grid = _grid(tester);
    expect(grid.left, 24);
    expect(grid.width, 342);
    expect(grid.height, 8 * 48 + 7 * 7);
    final cell = tester.getRect(
      find
          .descendant(
            of: find.byKey(TouchscreenTestPage.gridKey),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(cell.topLeft, grid.topLeft);
    expect(cell.height, 48);
    expect(cell.width, closeTo((342 - 5 * 7) / 6, .01));
    final caption = tester.getRect(find.text('0 de 48 áreas tocadas'));
    expect(caption.top - grid.bottom, 16);
    final live = tester.getRect(find.byKey(TestScaffold.liveKey));
    expect(grid.top - live.top, closeTo(live.bottom - caption.bottom, 1));
  });

  testWidgets('a drag across a row turns its 6 cells green', (tester) async {
    await _pump(tester);
    await _swipeRow(tester, 2);
    expect(find.text('6 de 48 áreas tocadas'), findsOneWidget);
    final colors = AppColors.light;
    final fills = _fills(tester);
    for (var i = 0; i < 48; i++) {
      expect(
        fills[i],
        i ~/ 6 == 2 ? colors.successSubtle : colors.card,
        reason: 'cell $i',
      );
    }
  });

  testWidgets('a second finger counts while the first is down', (tester) async {
    await _pump(tester);
    final grid = _grid(tester);
    final a = await tester.startGesture(grid.topLeft + const Offset(5, 5));
    await tester.pump();
    final b = await tester.startGesture(grid.bottomRight - const Offset(5, 5));
    await tester.pump();
    expect(find.text('2 de 48 áreas tocadas'), findsOneWidget);
    await a.up();
    await b.up();
  });

  testWidgets('every cell touched passes the test', (tester) async {
    final (results, _) = await _pump(tester);
    for (var row = 0; row < 8; row++) {
      await _swipeRow(tester, row);
    }
    await tester.pumpAndSettle();
    expect(results.runs[DeviceTest.touchscreen]?.result, TestResult.passed);
    expect(find.byType(TestResultView), findsOneWidget);
  });

  testWidgets('"Repetir" clears the grid', (tester) async {
    await _pump(tester);
    await _swipeRow(tester, 0);
    await tester.tap(find.text(_s.retry));
    await tester.pump();
    expect(find.text('0 de 48 áreas tocadas'), findsOneWidget);
  });

  testWidgets('"Falhou" saves failed and shows the result', (tester) async {
    final (results, _) = await _pump(tester);
    await tester.tap(find.text(_s.failed));
    await tester.pumpAndSettle();
    expect(results.runs[DeviceTest.touchscreen]?.result, TestResult.failed);
    expect(find.byType(TestResultView), findsOneWidget);
  });

  testWidgets('"Repetir" on the result starts again from a clear grid', (
    tester,
  ) async {
    final grid = TouchGridBloc();
    await _pump(tester, grid: grid);
    for (var row = 0; row < 8; row++) {
      await _swipeRow(tester, row);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text(_s.retry));
    await tester.pumpAndSettle();
    expect(find.byType(TestResultView), findsNothing);
    expect(grid.state.touched, isEmpty);
    expect(find.text('0 de 48 áreas tocadas'), findsOneWidget);
  });

  testWidgets('the grid reads its progress to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    expect(find.bySemanticsLabel('0 de 48 áreas tocadas'), findsOneWidget);
    semantics.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets('fits at text scale 2 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(_grid(tester).height, greaterThan(0));
    });
  }
}

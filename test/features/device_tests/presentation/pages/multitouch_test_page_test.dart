import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/application/multitouch_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/multitouch_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_scaffold.dart';

import 'test_page_harness.dart';

const _s = DeviceTestsStringsPt();

Future<(FakeTestResults, TestPageCalls)> _pump(
  WidgetTester tester, {
  bool dark = false,
  double textScale = 1,
  int? maxTouchPoints = 10,
}) => pumpTestPage(
  tester,
  test: DeviceTest.multitouch,
  dark: dark,
  textScale: textScale,
  providers: [
    BlocProvider<MultitouchBloc>(
      create: (_) => MultitouchBloc(
        ReadTestsOverview(
          FakeTestResults(),
          FakeTestCapabilities(
            TestCapabilities(maxTouchPoints: maxTouchPoints),
          ),
        ),
      )..add(const MultitouchStarted()),
    ),
  ],
  page: (calls) => MultitouchTestPage(
    onLeave: calls.left.add,
    onClose: () => calls.closed++,
  ),
);

Rect _area(WidgetTester tester) =>
    tester.getRect(find.byKey(MultitouchTestPage.areaKey));

void main() {
  for (final dark in [false, true]) {
    testWidgets('renders frame 40 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark);
      expect(find.text(_s.name(DeviceTest.multitouch)), findsOneWidget);
      expect(find.text(_s.instruction(DeviceTest.multitouch)), findsOneWidget);
      expect(find.text('0 toques'), findsOneWidget);
      expect(
        find.text('Mínimo 2 · este aparelho aceita até 10'),
        findsOneWidget,
      );
      expect(find.text(_s.failed), findsOneWidget);
      expect(find.text(_s.retry), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('without a reported limit the line reads only the minimum', (
    tester,
  ) async {
    await _pump(tester, maxTouchPoints: null);
    expect(find.text('Mínimo 2'), findsOneWidget);
  });

  testWidgets('lays out like frame 40: a 342 × 400 area, the count and '
      'limits 16 apart, centred in the live area', (tester) async {
    await _pump(tester);
    final area = _area(tester);
    expect(area.left, 24);
    expect(area.size, const Size(342, 400));
    final count = tester.getRect(find.text('0 toques'));
    expect(count.top - area.bottom, 16);
    final limits = tester.getRect(
      find.text('Mínimo 2 · este aparelho aceita até 10'),
    );
    expect(limits.top - count.bottom, 16);
    final live = tester.getRect(find.byKey(TestScaffold.liveKey));
    expect(area.top - live.top, closeTo(live.bottom - limits.bottom, 1));
  });

  testWidgets('one finger shows a numbered circle under it', (tester) async {
    await _pump(tester);
    final at = _area(tester).topLeft + const Offset(100, 100);
    final finger = await tester.startGesture(at);
    await tester.pump();
    expect(find.text('1 toque'), findsOneWidget);
    expect(tester.getCenter(find.text('1')), at);
    expect(find.byType(TestResultView), findsNothing);
    await finger.up();
  });

  testWidgets('two fingers at once pass the test', (tester) async {
    final (results, _) = await _pump(tester);
    final area = _area(tester);
    final a = await tester.startGesture(
      area.topLeft + const Offset(60, 60),
      pointer: 1,
    );
    await tester.pump();
    final b = await tester.startGesture(
      area.topLeft + const Offset(200, 200),
      pointer: 2,
    );
    await tester.pumpAndSettle();
    expect(results.runs[DeviceTest.multitouch]?.result, TestResult.passed);
    expect(find.byType(TestResultView), findsOneWidget);
    await a.up();
    await b.up();
  });

  testWidgets('"Falhou" saves failed and shows the result', (tester) async {
    final (results, _) = await _pump(tester);
    await tester.tap(find.text(_s.failed));
    await tester.pumpAndSettle();
    expect(results.runs[DeviceTest.multitouch]?.result, TestResult.failed);
  });

  testWidgets('"Repetir" on the result starts again with nothing seen', (
    tester,
  ) async {
    await _pump(tester);
    final area = _area(tester);
    final a = await tester.startGesture(area.center, pointer: 1);
    await tester.pump();
    final b = await tester.startGesture(area.center + const Offset(80, 0));
    await a.up();
    await b.up();
    await tester.pumpAndSettle();
    expect(find.byType(TestResultView), findsOneWidget);
    await tester.tap(find.text(_s.retry));
    await tester.pumpAndSettle();
    expect(find.byType(TestResultView), findsNothing);
    final element = tester.element(find.byType(MultitouchTestPage));
    expect(element.read<MultitouchBloc>().state.maxSeen, 0);
  });

  testWidgets('the area reads the touch count to a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    expect(find.bySemanticsLabel('0 toques'), findsOneWidget);
    semantics.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets('fits at text scale 2 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(_area(tester).height, greaterThan(0));
    });
  }
}

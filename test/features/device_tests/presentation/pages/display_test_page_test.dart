import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/features/device_tests/application/display_test_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/display_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_scaffold.dart';

import 'test_page_harness.dart';

const _s = DeviceTestsStringsPt();

Future<(FakeTestResults, TestPageCalls)> _pump(
  WidgetTester tester, {
  bool dark = false,
  double textScale = 1,
}) => pumpTestPage(
  tester,
  test: DeviceTest.display,
  dark: dark,
  textScale: textScale,
  providers: [BlocProvider<DisplayTestBloc>(create: (_) => DisplayTestBloc())],
  page: (calls) =>
      DisplayTestPage(onLeave: calls.left.add, onClose: () => calls.closed++),
);

Color? _panelColor(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byKey(DisplayTestPage.panelKey),
            matching: find.byType(Material),
          )
          .first,
    )
    .color;

void main() {
  for (final dark in [false, true]) {
    testWidgets('renders frame 38 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark);
      expect(find.text(_s.name(DeviceTest.display)), findsOneWidget);
      expect(find.text(_s.instruction(DeviceTest.display)), findsOneWidget);
      expect(find.text('Vermelho · 1 de 5'), findsOneWidget);
      expect(find.text(_s.question(DeviceTest.display)), findsOneWidget);
      expect(find.text(_s.failed), findsOneWidget);
      expect(find.text(_s.passed), findsOneWidget);
      expect(_panelColor(tester), AppColors.testPattern.first);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the panel fills the live area above the dots and caption, '
      '20 corners, 24 from the sides', (tester) async {
    await _pump(tester);
    final live = tester.getRect(find.byKey(TestScaffold.liveKey));
    final panel = tester.getRect(find.byKey(DisplayTestPage.panelKey));
    expect(panel.left, 24);
    expect(panel.width, 342);
    expect(panel.top, live.top + 24);
    final caption = tester.getRect(find.text('Vermelho · 1 de 5'));
    expect(caption.bottom, closeTo(live.bottom - 24, 1));
    // Dots 16 tall, 16 above and below them.
    expect(caption.top - panel.bottom, closeTo(16 + 16 + 16, 1));
  });

  testWidgets('a tap on the panel shows the next colour and caption', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(DisplayTestPage.panelKey));
    await tester.pump();
    expect(find.text('Verde · 2 de 5'), findsOneWidget);
    expect(_panelColor(tester), AppColors.testPattern[1]);
  });

  testWidgets('the panel reads its colour to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    expect(
      tester.getSemantics(find.byKey(DisplayTestPage.panelKey)),
      matchesSemantics(
        label: 'Vermelho · 1 de 5',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
  });

  for (final (label, result) in [
    ('Passou', TestResult.passed),
    ('Falhou', TestResult.failed),
  ]) {
    testWidgets('"$label" saves ${result.name} and shows the result', (
      tester,
    ) async {
      final (results, _) = await _pump(tester);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.display]?.result, result);
      expect(find.byType(TestResultView), findsOneWidget);
      expect(
        find.text(_s.resultBody(DeviceTest.display, result)),
        findsOneWidget,
      );
    });
  }

  for (final dark in [false, true]) {
    testWidgets('fits at text scale 2 (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.byKey(DisplayTestPage.panelKey), findsOneWidget);
    });
  }
}

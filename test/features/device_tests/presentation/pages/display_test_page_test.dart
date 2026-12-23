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
import 'package:spectra/features/device_tests/presentation/widgets/visuals/device_visuals.dart';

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

/// Opens the full-screen run from the start button.
Future<void> _start(WidgetTester tester) async {
  await tester.tap(find.byKey(DisplayTestPage.startKey));
  await tester.pumpAndSettle();
}

Color? _runColor(WidgetTester tester) =>
    ((tester
                        .widget<GestureDetector>(
                          find.byKey(DisplayTestPage.panelKey),
                        )
                        .child!
                    as DecoratedBox)
                .decoration
            as BoxDecoration)
        .color;

void main() {
  for (final dark in [false, true]) {
    testWidgets('renders the design (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      await _pump(tester, dark: dark);
      expect(find.text(_s.name(DeviceTest.display)), findsOneWidget);
      expect(find.text(_s.displayIdle), findsOneWidget);
      expect(find.text(_s.instruction(DeviceTest.display)), findsOneWidget);
      expect(find.text(_s.displayStart), findsOneWidget);
      expect(find.text(_s.question(DeviceTest.display)), findsOneWidget);
      expect(find.text(_s.failed), findsOneWidget);
      expect(find.text(_s.passed), findsOneWidget);
      expect(find.byKey(DisplayTestPage.panelKey), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the card holds the six samples, the first outlined', (
    tester,
  ) async {
    await _pump(tester);
    final row = tester.widget<SwatchRow>(find.byType(SwatchRow));
    expect(row.current, 0);
    expect(row.colors, AppColors.testPattern);
    expect(row.gradient, isNotNull);
    final swatches = tester.getRect(find.byType(SwatchRow));
    expect(swatches.height, 70);
    // The start button sits under the card, above the question.
    final start = tester.getRect(find.byKey(DisplayTestPage.startKey));
    expect(start.top, greaterThan(swatches.bottom));
    expect(start.height, 52);
    expect(
      tester.getTopLeft(find.text(_s.question(DeviceTest.display))).dy,
      greaterThan(start.bottom),
    );
  });

  testWidgets('the start button opens the run in the first colour', (
    tester,
  ) async {
    await _pump(tester);
    await _start(tester);
    final screen = tester.getRect(find.byKey(DisplayTestPage.panelKey));
    expect(screen.size, const Size(390, 844));
    expect(_runColor(tester), AppColors.testPattern.first);
  });

  testWidgets('each tap on the run shows the next step; the last ends it', (
    tester,
  ) async {
    await _pump(tester);
    await _start(tester);
    for (var i = 1; i < AppColors.testPattern.length; i++) {
      await tester.tap(find.byKey(DisplayTestPage.panelKey));
      await tester.pump();
      expect(_runColor(tester), AppColors.testPattern[i]);
    }
    // The gradient.
    await tester.tap(find.byKey(DisplayTestPage.panelKey));
    await tester.pump();
    expect(_runColor(tester), isNull);
    // The tap on the gradient returns to the test, on the first sample.
    await tester.tap(find.byKey(DisplayTestPage.panelKey));
    await tester.pumpAndSettle();
    expect(find.byKey(DisplayTestPage.panelKey), findsNothing);
    expect(find.text(_s.displayStart), findsOneWidget);
    expect(tester.widget<SwatchRow>(find.byType(SwatchRow)).current, 0);
  });

  testWidgets('Android back leaves the run for the test', (tester) async {
    await _pump(tester);
    await _start(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(DisplayTestPage.panelKey), findsNothing);
    expect(find.text(_s.displayStart), findsOneWidget);
  });

  testWidgets('the run reads its step to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    await _start(tester);
    expect(
      tester.getSemantics(find.byKey(DisplayTestPage.panelKey)),
      matchesSemantics(
        label: 'Vermelho · 1 de 6',
        isButton: true,
        hasTapAction: true,
        isLiveRegion: true,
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
      expect(find.byKey(DisplayTestPage.startKey), findsOneWidget);
    });
  }
}

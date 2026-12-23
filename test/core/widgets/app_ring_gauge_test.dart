import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_ring_gauge.dart';

import '../../helpers/pump_app.dart';

RingGaugePainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(AppRingGauge.paintKey)).painter!
        as RingGaugePainter;

void main() {
  testBothThemes('fills to the value with the accent and shows the label', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppRingGauge(
        value: .38,
        label: '38%',
        caption: 'CPU',
        accent: AppAccent.violet,
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    expect(find.text('38%'), findsOneWidget);
    expect(find.text('CPU'), findsOneWidget);
    final p = _painter(tester);
    expect(p.fraction, closeTo(.38, 1e-9));
    expect(p.color, colors.accent(AppAccent.violet));
    expect(p.track, colors.track);
  });

  testBothThemes('colours given for a coloured surface replace the accent, the '
      'track and the reading', (tester, dark) async {
    const arc = Color(0xFF93C5FD);
    const track = Color(0x33FFFFFF);
    const label = Color(0xFFFFFFFF);
    await pumpApp(
      tester,
      const AppRingGauge(
        value: .5,
        label: '50%',
        accent: AppAccent.violet,
        color: arc,
        trackColor: track,
        labelColor: label,
      ),
      dark: dark,
    );
    final p = _painter(tester);
    expect(p.color, arc);
    expect(p.track, track);
    expect(tester.widget<Text>(find.text('50%')).style!.color, label);
  });

  testWidgets('clamps the value and a null value is the empty track', (
    tester,
  ) async {
    await pumpApp(tester, const AppRingGauge(value: 4));
    expect(_painter(tester).fraction, 1);
    await pumpApp(tester, const AppRingGauge(value: null));
    await tester.pumpAndSettle();
    expect(_painter(tester).fraction, 0);
  });

  testWidgets('animates to a new value', (tester) async {
    await pumpApp(tester, const AppRingGauge(value: .2));
    await pumpApp(tester, const AppRingGauge(value: .8));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_painter(tester).fraction, inExclusiveRange(.2, .8));
    await tester.pumpAndSettle();
    expect(_painter(tester).fraction, closeTo(.8, 1e-9));
  });

  testWidgets('paints without errors', (tester) async {
    await pumpApp(tester, const AppRingGauge(value: .5, label: '50'));
    expect(
      find.byKey(AppRingGauge.paintKey),
      paints
        ..arc()
        ..arc(),
    );
  });

  testWidgets('semanticLabel is what a screen reader hears', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const AppRingGauge(value: .5, label: '50', semanticLabel: 'RAM 50%'),
    );
    expect(find.bySemanticsLabel('RAM 50%'), findsOneWidget);
    expect(find.bySemanticsLabel('50'), findsNothing);
    handle.dispose();
  });
}

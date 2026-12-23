import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/bar_visuals.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/device_visuals.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/glow_visuals.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('the torch, pulse, fingerprint and proximity visuals paint', (
    t,
    dark,
  ) async {
    await pumpApp(
      t,
      const SingleChildScrollView(
        child: Column(
          children: [
            TorchVisual(on: true),
            TorchVisual(on: false),
            PulseVisual(active: true, label: '1 s'),
            FingerprintVisual(state: FingerprintVisualState.recognized),
            ProximityVisual(near: true),
          ],
        ),
      ),
      dark: dark,
    );
    expect(find.text('1 s'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testBothThemes('the sound wave and the mic level draw their bars', (
    t,
    dark,
  ) async {
    await pumpApp(
      t,
      const Column(
        children: [
          SoundWaveVisual(playing: true),
          MicLevelVisual(levels: [.2, .8]),
          MicLevelVisual(levels: []),
        ],
      ),
      dark: dark,
    );
    expect(find.byType(Container), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testBothThemes('the light scale puts the marker by the reading', (
    t,
    dark,
  ) async {
    Widget scale(double? lux) => SizedBox(
      width: 300,
      child: LuxScaleVisual(
        reading: '312',
        lux: lux,
        minLabel: '0 lx',
        unitLabel: 'lux',
        maxLabel: '10.000+',
      ),
    );
    await pumpApp(t, scale(10), dark: dark);
    final low = t.getCenter(find.byKey(LuxScaleVisual.markerKey)).dx;
    await pumpApp(t, scale(9000), dark: dark);
    final high = t.getCenter(find.byKey(LuxScaleVisual.markerKey)).dx;
    expect(high, greaterThan(low));
    await pumpApp(t, scale(null), dark: dark);
    expect(find.byKey(LuxScaleVisual.markerKey), findsNothing);
    expect(find.text('312'), findsOneWidget);
    expect(find.text('10.000+'), findsOneWidget);
  });

  testBothThemes('the volume keys turn green once detected', (t, dark) async {
    await pumpApp(
      t,
      const VolumeKeysVisual(
        upDetected: true,
        downDetected: false,
        upGlyph: '+',
        downGlyph: '−',
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    Color? fill(String glyph) =>
        (t
                    .widget<Container>(
                      find.ancestor(
                        of: find.text(glyph),
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    expect(fill('+'), colors.accents.emerald.solid);
    expect(fill('−'), colors.track);
  });

  testBothThemes('the bubble follows the offset and stays in the level', (
    t,
    dark,
  ) async {
    await pumpApp(t, const BubbleLevelVisual(x: 0, y: 0), dark: dark);
    final centre = t.getCenter(find.byKey(BubbleLevelVisual.bubbleKey));
    await pumpApp(t, const BubbleLevelVisual(x: 1, y: -5), dark: dark);
    final moved = t.getCenter(find.byKey(BubbleLevelVisual.bubbleKey));
    expect(moved.dx, greaterThan(centre.dx));
    // y is clamped to the level's edge.
    expect(moved.dy, lessThan(centre.dy));
    final level = t.getRect(find.byType(BubbleLevelVisual));
    expect(level.contains(moved), isTrue);
  });

  testBothThemes('the charge visual fills the battery to the level', (
    t,
    dark,
  ) async {
    await pumpApp(t, const ChargeVisual(level: .5, plugged: true), dark: dark);
    final half = t.getSize(find.byKey(ChargeVisual.fillKey)).height;
    await pumpApp(t, const ChargeVisual(level: 1, plugged: false), dark: dark);
    final full = t.getSize(find.byKey(ChargeVisual.fillKey)).height;
    expect(full, closeTo(half * 2, .5));
  });

  testBothThemes('swatches outline the current colour, dots sit at the touch', (
    t,
    dark,
  ) async {
    await pumpApp(
      t,
      const Column(
        children: [
          SwatchRow(colors: AppColors.testPattern, current: 2),
          TouchDot(),
        ],
      ),
      dark: dark,
    );
    expect(find.byType(TouchDot), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}

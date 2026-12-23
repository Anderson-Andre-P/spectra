import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_ring_gauge.dart';
import 'package:spectra/core/widgets/app_tone.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/device_hero_card.dart';

import '../../../helpers/pump_app.dart';

const _hero = SizedBox(
  width: 342,
  child: DeviceHeroCard(
    name: 'Pixel 8 Pro',
    details: 'Google · husky · Tensor G3 · 9 núcleos',
  ),
);

void main() {
  testBothThemes('shows the label, the name and the details', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _hero, dark: dark);
    expect(
      find.text(const DeviceStringsPt().yourDevice.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text('Pixel 8 Pro'), findsOneWidget);
    expect(find.text('Google · husky · Tensor G3 · 9 núcleos'), findsOneWidget);
    expect(find.byType(Wrap), findsNothing);
  });

  testBothThemes('the whole card is the blue gradient, rounded', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _hero, dark: dark);
    final box = tester.widget<DecoratedBox>(
      find.byKey(DeviceHeroCard.gradientKey),
    );
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.gradient, AppHeroTone.blue.gradient);
    expect(decoration.borderRadius, isNotNull);
  });

  testBothThemes('the name is solid white, the label and details softer', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _hero, dark: dark);
    final overline = find.text(
      const DeviceStringsPt().yourDevice.toUpperCase(),
    );
    expect(tester.widget<Text>(overline).style!.color, AppHeroInk.muted);
    expect(
      tester.widget<Text>(find.text('Pixel 8 Pro')).style!.color,
      AppHeroInk.strong,
    );
    expect(
      tester
          .widget<Text>(find.text('Google · husky · Tensor G3 · 9 núcleos'))
          .style!
          .color,
      AppHeroInk.detail,
    );
    expect(
      find.ancestor(of: overline, matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testBothThemes('the rings are light arcs on a translucent track, white '
      'readings', (tester, dark) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 342,
        child: DeviceHeroCard(
          name: 'Pixel 8 Pro',
          details: 'Google',
          gauges: [
            DeviceHeroGauge(
              label: 'CPU',
              reading: '37%',
              value: .37,
              accent: AppAccent.blue,
            ),
            DeviceHeroGauge(
              label: 'RAM',
              reading: '43%',
              value: .43,
              accent: AppAccent.emerald,
            ),
            DeviceHeroGauge(
              label: 'BAT',
              reading: '82%',
              value: .82,
              accent: AppAccent.amber,
            ),
          ],
        ),
      ),
      dark: dark,
    );
    final rings = tester.widgetList<AppRingGauge>(find.byType(AppRingGauge));
    expect(rings.map((r) => r.color), [
      AppHeroInk.ringBlue,
      AppHeroInk.ringMint,
      AppHeroInk.ringAmber,
    ]);
    expect(
      rings.every(
        (r) =>
            r.trackColor == AppHeroInk.ringTrack &&
            r.labelColor == AppHeroInk.strong,
      ),
      isTrue,
    );
  });

  testBothThemes('shows the status pill and a ring for each gauge', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 342,
        child: DeviceHeroCard(
          name: 'Pixel 8 Pro',
          details: 'Google',
          status: 'Normal',
          statusTone: AppTone.success,
          gauges: [
            DeviceHeroGauge(
              label: 'CPU',
              reading: '37%',
              value: .37,
              accent: AppAccent.blue,
            ),
            DeviceHeroGauge(
              label: 'RAM',
              reading: '—',
              value: null,
              accent: AppAccent.violet,
            ),
          ],
        ),
      ),
      dark: dark,
    );
    expect(find.byKey(DeviceHeroCard.statusKey), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.byType(AppRingGauge), findsNWidgets(2));
    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('37%'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testBothThemes('no status and no gauges draws neither', (tester, dark) async {
    await pumpApp(tester, _hero, dark: dark);
    expect(find.byKey(DeviceHeroCard.statusKey), findsNothing);
    expect(find.byType(AppRingGauge), findsNothing);
  });
}

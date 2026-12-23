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

  testBothThemes('the top is the blue gradient, rounded', (tester, dark) async {
    await pumpApp(tester, _hero, dark: dark);
    final top = tester.widget<DecoratedBox>(
      find.byKey(DeviceHeroCard.gradientKey),
    );
    expect(
      (top.decoration as BoxDecoration).gradient,
      AppHeroTone.blue.gradient,
    );
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(DeviceHeroCard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).borderRadius, isNotNull);
  });

  testBothThemes('the label is solid white, the rest white at 92%', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _hero, dark: dark);
    final overline = find.text(
      const DeviceStringsPt().yourDevice.toUpperCase(),
    );
    expect(tester.widget<Text>(overline).style!.color, const Color(0xFFFFFFFF));
    expect(
      tester.widget<Text>(find.text('Pixel 8 Pro')).style!.color,
      const Color(0xFFFFFFFF).withValues(alpha: .92),
    );
    expect(
      find.ancestor(of: overline, matching: find.byType(Opacity)),
      findsNothing,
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

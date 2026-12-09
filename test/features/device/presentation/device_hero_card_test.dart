import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/device_hero_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows the name, the details and a chip each', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const DeviceHeroCard(
        name: 'Pixel 8 Pro',
        details: 'Google · husky · Tensor G3',
        chips: ['Android 15', 'API 35'],
      ),
      dark: dark,
    );
    expect(
      find.text(const DeviceStringsPt().yourDevice.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text('Pixel 8 Pro'), findsOneWidget);
    expect(find.text('Google · husky · Tensor G3'), findsOneWidget);
    expect(find.text('Android 15'), findsOneWidget);
    expect(find.text('API 35'), findsOneWidget);
  });

  testBothThemes('without chips there is no chip row', (tester, dark) async {
    await pumpApp(
      tester,
      const DeviceHeroCard(name: 'X', details: 'Y', chips: []),
      dark: dark,
    );
    expect(find.byType(Wrap), findsNothing);
  });

  testBothThemes('the overline is solid white on the blue card', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const DeviceHeroCard(name: 'X', details: 'Y', chips: []),
      dark: dark,
    );
    final overline = find.text(
      const DeviceStringsPt().yourDevice.toUpperCase(),
    );
    expect(tester.widget<Text>(overline).style!.color, const Color(0xFFFFFFFF));
    expect(
      find.ancestor(of: overline, matching: find.byType(Opacity)),
      findsNothing,
    );
  });
}

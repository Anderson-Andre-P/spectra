import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testBothThemes('is the compact card of frame 30', (tester, dark) async {
    // The test font is wider than Inter: a short line keeps one row.
    await pumpApp(
      tester,
      const SizedBox(
        width: 342,
        child: DeviceHeroCard(name: 'Pixel 8 Pro', details: 'Google · husky'),
      ),
      dark: dark,
    );
    final card = tester.getRect(find.byType(DeviceHeroCard));
    double top(String text) => tester.getTopLeft(find.text(text)).dy - card.top;
    expect(card.height, 105);
    expect(top(const DeviceStringsPt().yourDevice.toUpperCase()), 18);
    expect(top('Pixel 8 Pro'), 37);
    expect(top('Google · husky'), 71);
    expect(tester.getTopLeft(find.text('Pixel 8 Pro')).dx - card.left, 18);
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(DeviceHeroCard),
        matching: find.byType(Container),
      ),
    );
    expect(
      (box.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(20),
    );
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
}

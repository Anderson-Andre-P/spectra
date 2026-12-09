import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_switch.dart';
import 'package:spectra/core/widgets/app_switch_tile.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool value,
    required List<bool> taps,
    bool dark = false,
    double textScale = 1,
  }) => pumpApp(
    tester,
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: AppSwitchTile(
        icon: Icons.history,
        title: 'Title',
        subtitle:
            'Registra CPU, memória, bateria e temperatura com o app fechado',
        value: value,
        onChanged: taps.add,
      ),
    ),
    dark: dark,
  );

  testBothThemes('shows the texts and the switch state', (tester, dark) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pump(tester, value: true, taps: [], dark: dark);
    expect(find.text('Title'), findsOneWidget);
    final box = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(AppSwitch),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((box.decoration! as BoxDecoration).color, c.primary);
    await pump(tester, value: false, taps: [], dark: dark);
    await tester.pumpAndSettle();
    final off = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(AppSwitch),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((off.decoration! as BoxDecoration).color, c.textMuted);
  });

  testWidgets('tapping the row asks for the opposite value', (tester) async {
    final taps = <bool>[];
    await pump(tester, value: false, taps: taps);
    await tester.tap(find.text('Title'));
    expect(taps, [true]);
  });

  testWidgets('a screen reader hears one toggled switch', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, value: true, taps: []);
    expect(
      tester.getSemantics(find.byType(AppSwitchTile)),
      matchesSemantics(
        label: 'Title',
        hint: 'Registra CPU, memória, bateria e temperatura com o app fechado',
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('does not overflow at text scale 2', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pump(tester, value: true, taps: [], textScale: 2);
    expect(tester.takeException(), isNull);
  });
}

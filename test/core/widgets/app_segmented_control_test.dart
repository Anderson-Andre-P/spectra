import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_interactive.dart';
import 'package:spectra/core/widgets/app_segmented_control.dart';

import '../../helpers/pump_app.dart';

enum _Choice { light, dark, system }

const _options = <(_Choice, String)>[
  (_Choice.light, 'Claro'),
  (_Choice.dark, 'Escuro'),
  (_Choice.system, 'Sistema'),
];

Widget _control(ValueChanged<_Choice> onChanged) => SizedBox(
  width: 320,
  child: AppSegmentedControl<_Choice>(
    options: _options,
    selected: _Choice.light,
    onChanged: onChanged,
  ),
);

void main() {
  testBothThemes('tapping an option reports its value', (tester, dark) async {
    _Choice? picked;
    await pumpApp(tester, _control((v) => picked = v), dark: dark);

    await tester.tap(find.text('Escuro'));

    expect(picked, _Choice.dark);
  });

  testBothThemes('only the selected option is flagged selected', (
    tester,
    dark,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _control((_) {}), dark: dark);

    expect(
      tester.getSemantics(find.text('Claro')),
      matchesSemantics(
        label: 'Claro',
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        isSelected: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Escuro')),
      matchesSemantics(
        label: 'Escuro',
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testBothThemes('keeps a 48 px tap target and fits at text scale 2.0', (
    tester,
    dark,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, _control((_) {}), dark: dark);

    expect(tester.takeException(), isNull);
    final option = find.ancestor(
      of: find.text('Claro'),
      matching: find.byType(AppInteractive),
    );
    expect(tester.getSize(option).height, greaterThanOrEqualTo(48));
  });

  testBothThemes('the selected segment is a solid blue pill with white text', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _control((_) {}), dark: dark);

    Material surface(String label) => tester.widget<Material>(
      find
          .descendant(
            of: find.ancestor(
              of: find.text(label),
              matching: find.byType(AppInteractive),
            ),
            matching: find.byType(Material),
          )
          .first,
    );
    TextStyle style(String label) =>
        tester.widget<Text>(find.text(label)).style!;

    expect(surface('Claro').color, c.primary);
    expect(style('Claro').color, c.onPrimary);
    expect(style('Claro').fontWeight, FontWeight.w700);
    expect(surface('Escuro').color, Colors.transparent);
    expect(style('Escuro').color, c.textMuted);
  });
}

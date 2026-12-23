import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_section_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('the card shows its title in caps, trailing and children', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppSectionCard(
        title: 'Composition',
        trailing: '12 GB',
        children: [Text('body')],
      ),
      dark: dark,
    );
    expect(find.text('COMPOSITION'), findsOneWidget);
    expect(find.text('12 GB'), findsOneWidget);
    expect(find.text('body'), findsOneWidget);
  });

  testBothThemes('a legend row shows name, value and detail', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppLegendRow(
        name: 'Used',
        value: '5.2 GB',
        detail: '43%',
        accent: AppAccent.indigo,
      ),
      dark: dark,
    );
    expect(find.text('Used'), findsOneWidget);
    expect(find.text('5.2 GB'), findsOneWidget);
    expect(find.text('43%'), findsOneWidget);
  });

  testBothThemes('the spec grid fills rows of two and an odd last one', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppSpecGrid(
        specs: [('Type', 'LPDDR5X'), ('Speed', '8533'), ('A', 'b')],
      ),
      dark: dark,
    );
    expect(find.text('TYPE'), findsOneWidget);
    expect(find.text('LPDDR5X'), findsOneWidget);
    expect(find.text('A'.toUpperCase()), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('TYPE')).dy,
      tester.getTopLeft(find.text('SPEED')).dy,
    );
    expect(
      tester.getTopLeft(find.text('A')).dy,
      greaterThan(tester.getTopLeft(find.text('TYPE')).dy),
    );
  });

  testBothThemes('the section card and the spec tiles are rounded as the '
      'design draws them', (tester, dark) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          AppSectionCard(title: 'T', children: [Text('body')]),
          AppSpecGrid(specs: [('A', '1')]),
        ],
      ),
      dark: dark,
    );
    final radii = [
      for (final m in tester.widgetList<Material>(
        find.descendant(
          of: find.byType(Column).first,
          matching: find.byType(Material),
        ),
      ))
        if (m.shape is RoundedRectangleBorder)
          (m.shape! as RoundedRectangleBorder).borderRadius,
    ];
    expect(radii.first, AppRadius.brX2l);
    expect(radii.last, AppRadius.brSpec);
  });
}

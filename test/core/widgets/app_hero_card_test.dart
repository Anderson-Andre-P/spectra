import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_hero_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows overline, value, unit, detail and trailing', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppHeroCard(
        overline: 'Tensor G3',
        value: '38',
        unit: '%',
        detail: '9 cores',
        liveLabel: 'LIVE',
        trailing: AppHeroStatBox(label: 'Temp', value: '41°C'),
      ),
      dark: dark,
    );
    expect(find.text('TENSOR G3'), findsOneWidget);
    expect(find.text('38'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
    expect(find.text('9 cores'), findsOneWidget);
    expect(find.byKey(AppHeroCard.liveKey), findsOneWidget);
    expect(find.text('TEMP'), findsOneWidget);
    expect(find.text('41°C'), findsOneWidget);
  });

  testBothThemes('optional parts are absent when not given', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppHeroCard(overline: 'Memory', value: '12'),
      dark: dark,
    );
    expect(find.byKey(AppHeroCard.liveKey), findsNothing);
  });

  testWidgets('paints the gradient of its tone', (tester) async {
    await pumpApp(
      tester,
      const AppHeroCard(overline: 'GPU', value: '24', tone: AppHeroTone.sky),
    );
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(AppHeroCard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.gradient, AppHeroTone.sky.gradient);
  });

  testWidgets('semanticLabel replaces the texts', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const AppHeroCard(overline: 'CPU', value: '1', semanticLabel: 'CPU 1'),
    );
    expect(find.bySemanticsLabel('CPU 1'), findsOneWidget);
    handle.dispose();
  });
}

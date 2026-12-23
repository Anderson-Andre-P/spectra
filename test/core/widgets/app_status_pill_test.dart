import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_status_pill.dart';
import 'package:spectra/core/widgets/app_tone.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final tone in AppTone.values) {
    testBothThemes('${tone.name} pill shows its label and tint', (
      tester,
      dark,
    ) async {
      await pumpApp(
        tester,
        AppStatusPill(label: 'Normal', tone: tone),
        dark: dark,
      );
      final colors = dark ? AppColors.dark : AppColors.light;
      expect(find.text('Normal'), findsOneWidget);
      expect(find.byKey(AppStatusPill.dotKey), findsOneWidget);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AppStatusPill),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (box.decoration as BoxDecoration).color,
        colors.toneBackground(tone),
      );
    });
  }

  testWidgets('dot can be hidden', (tester) async {
    await pumpApp(tester, const AppStatusPill(label: 'x', dot: false));
    expect(find.byKey(AppStatusPill.dotKey), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_chip.dart';

import '../../helpers/pump_app.dart';

Color? _bg(WidgetTester tester) =>
    (tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(AppChip),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration)
        .color;

void main() {
  testBothThemes('default chip is the primary subtle blue', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, const AppChip(label: 'AArch64'), dark: dark);
    final colors = dark ? AppColors.dark : AppColors.light;
    expect(find.text('AArch64'), findsOneWidget);
    expect(_bg(tester), colors.primarySubtle);
  });

  testBothThemes('an accent chip uses the accent tint and icon', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppChip(label: 'Wi-Fi', accent: AppAccent.violet, icon: Icons.wifi),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    expect(_bg(tester), colors.accentTint(AppAccent.violet));
    expect(
      tester.widget<Icon>(find.byType(Icon)).color,
      colors.accent(AppAccent.violet),
    );
  });

  testBothThemes('the wrap holds every chip', (tester, dark) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 200,
        child: AppChipWrap(
          chips: [
            AppChip(label: 'one'),
            AppChip(label: 'two'),
            AppChip(label: 'three'),
            AppChip(label: 'four'),
          ],
        ),
      ),
      dark: dark,
    );
    expect(find.byType(AppChip), findsNWidgets(4));
  });
}

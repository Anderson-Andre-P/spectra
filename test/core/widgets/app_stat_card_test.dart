import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_progress_bar.dart';
import 'package:spectra/core/widgets/app_stat_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows label in caps, value, unit, caption and bar', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppStatCard(
        label: 'Bateria',
        value: '82',
        unit: '%',
        caption: 'Descarregando',
        progress: .82,
        tone: AppTone.success,
      ),
      dark: dark,
    );
    expect(find.text('BATERIA'), findsOneWidget);
    expect(find.text('82 %', findRichText: true), findsOneWidget);
    expect(find.text('Descarregando'), findsOneWidget);
    final bar = tester.widget<AppProgressBar>(find.byType(AppProgressBar));
    final c = dark ? AppColors.dark : AppColors.light;
    expect(bar.value, .82);
    expect(bar.color, c.success);
  });

  testBothThemes('has no bar without progress', (tester, dark) async {
    await pumpApp(
      tester,
      const AppStatCard(label: 'RAM', value: '5,2'),
      dark: dark,
    );
    expect(find.byType(AppProgressBar), findsNothing);
  });

  for (final tone in [AppTone.primary, AppTone.success, AppTone.alert]) {
    testBothThemes(
      'the icon is a solid ${tone.name} badge with a white glyph',
      (tester, dark) async {
        final c = dark ? AppColors.dark : AppColors.light;
        await pumpApp(
          tester,
          AppStatCard(
            label: 'CPU',
            value: '12',
            icon: Icons.memory,
            tone: tone,
          ),
          dark: dark,
        );
        final badge = tester.widget<AppIconBox>(find.byType(AppIconBox));
        expect(badge.solid, isTrue);
        expect(badge.tone, tone);
        expect(
          tester.getSize(find.byType(AppIconBox)).width,
          AppSizes.statBadge,
        );
        final box = tester.widget<Container>(
          find.descendant(
            of: find.byType(AppIconBox),
            matching: find.byType(Container),
          ),
        );
        expect((box.decoration! as BoxDecoration).color, c.toneSolid(tone));
        expect(
          tester.widget<Icon>(find.byIcon(Icons.memory)).color,
          c.onPrimary,
        );
      },
    );
  }
}

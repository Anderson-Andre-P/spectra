import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_progress_bar.dart';
import 'package:spectra/core/widgets/app_stat_card.dart';
import 'package:spectra/core/widgets/app_tone.dart';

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
}

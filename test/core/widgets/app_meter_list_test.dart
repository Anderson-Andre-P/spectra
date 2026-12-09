import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_meter_list.dart';
import 'package:spectra/core/widgets/app_progress_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows a label, reading and bar per meter', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppMeterList(
        meters: [
          AppMeter(label: 'Núcleo 0', reading: '2,91 GHz', progress: 1),
          AppMeter(label: 'Núcleo 1', reading: '1,70 GHz', progress: .6),
        ],
      ),
      dark: dark,
    );
    expect(find.text('Núcleo 0'), findsOneWidget);
    expect(find.text('1,70 GHz'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsNWidgets(2));
    expect(
      tester.widget<Text>(find.text('2,91 GHz')).style!.color,
      (dark ? AppColors.dark : AppColors.light).primaryForeground,
    );
  });
}

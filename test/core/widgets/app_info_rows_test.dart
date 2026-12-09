import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_info_rows.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows every label with its value', (tester, dark) async {
    await pumpApp(
      tester,
      const AppInfoRows(
        rows: [
          AppInfoRow('Modelo', 'Pixel 8 Pro'),
          AppInfoRow('Placa', 'husky'),
        ],
      ),
      dark: dark,
    );
    expect(find.text('Modelo'), findsOneWidget);
    expect(find.text('Pixel 8 Pro'), findsOneWidget);
    expect(find.text('Placa'), findsOneWidget);
    expect(find.text('husky'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testBothThemes('shows a row action and calls it when tapped', (
    tester,
    dark,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppInfoRows(
        rows: [
          AppInfoRow('Rede', '—', action: ('Permitir', () => taps++)),
          const AppInfoRow('Sinal', '-50 dBm'),
        ],
      ),
      dark: dark,
    );
    expect(find.text('Permitir'), findsOneWidget);
    expect(find.byType(TextButton), findsOneWidget);
    await tester.tap(find.text('Permitir'));
    expect(taps, 1);
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_tokens.dart';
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
    // Inline: same line as the value, and the row is no taller.
    expect(
      tester.getCenter(find.text('Permitir')).dy,
      tester.getCenter(find.text('—')).dy,
    );
    await tester.tap(find.text('Permitir'));
    expect(taps, 1);
  });

  testBothThemes('an action does not make its row taller', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      AppInfoRows(
        rows: [
          AppInfoRow('Rede', '—', action: ('Permitir', () {})),
          const AppInfoRow('Sinal', '—'),
        ],
      ),
      dark: dark,
    );
    Rect rowHeight(Finder f) =>
        tester.getRect(find.ancestor(of: f, matching: find.byType(Row)).first);
    expect(
      rowHeight(find.text('Rede')).height,
      rowHeight(find.text('Sinal')).height,
    );
  });

  testBothThemes('the action is a reachable button of touch-target size', (
    tester,
    dark,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpApp(
      tester,
      AppInfoRows(
        rows: [
          AppInfoRow(
            'Rede',
            '—',
            action: ('Permitir', () => taps++),
            actionSemanticLabel: 'Permitir localização',
          ),
        ],
      ),
      dark: dark,
    );
    final size = tester.getSize(
      find.ancestor(of: find.text('Permitir'), matching: find.byType(InkWell)),
    );
    expect(size.width, greaterThanOrEqualTo(AppSizes.minTouchTarget));
    expect(size.height, greaterThanOrEqualTo(AppSizes.minTouchTarget));

    final node = tester.getSemantics(
      find.bySemanticsLabel('Permitir localização'),
    );
    expect(
      node,
      isSemantics(
        label: 'Permitir localização',
        isButton: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.tap(find.semantics.byLabel('Permitir localização'));
    expect(taps, 1);
    semantics.dispose();
  });
}

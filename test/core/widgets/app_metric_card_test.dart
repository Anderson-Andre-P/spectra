import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_metric_card.dart';

import '../../helpers/pump_app.dart';

Widget _card({double? progress = .55}) => SizedBox(
  width: 167,
  child: AppMetricCard(
    title: 'Armazenamento',
    icon: Icons.storage,
    value: '142',
    unit: 'GB',
    caption: 'de 256 GB · 114 GB livres',
    progress: progress,
    semanticLabel: 'Armazenamento, 142 GB, de 256 GB · 114 GB livres',
  ),
);

void main() {
  testBothThemes('shows the title in caps, the reading and the caption', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _card(), dark: dark);
    expect(find.text('ARMAZENAMENTO'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('GB'), findsOneWidget);
    expect(find.text('de 256 GB · 114 GB livres'), findsOneWidget);
    expect(find.byIcon(Icons.storage), findsOneWidget);
  });

  testBothThemes('lays out as the frame\'s "Cartão de métrica"', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _card(), dark: dark);
    final card = tester.getRect(find.byType(AppMetricCard));
    Offset at(Finder f) => tester.getTopLeft(f) - card.topLeft;
    final icon = tester.getRect(find.byIcon(Icons.storage));
    expect(icon.size, const Size(24, 24));
    expect(icon.right - card.left, 152);
    expect(icon.top - card.top, 15);
    expect(at(find.text('142')).dy, 45);
    expect(at(find.text('de 256 GB · 114 GB livres')).dy, 87);
    final bar = tester.getRect(find.byKey(AppMetricCard.barKey));
    expect(bar.top - card.top, 107);
    expect(bar.height, 6);
    expect(bar.width, 137);
    expect(card.height, 128);
  });

  testBothThemes('the bar fills its share in the tone, on its subtle track', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _card(), dark: dark);
    final c = dark ? AppColors.dark : AppColors.light;
    final fill = tester.getRect(find.byKey(AppMetricCard.fillKey));
    expect(fill.width, closeTo(137 * .55, .01));
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byKey(AppMetricCard.fillKey),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      c.primary,
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.storage)).color, c.primary);
  });

  testBothThemes('no progress, no bar', (tester, dark) async {
    await pumpApp(tester, _card(progress: null), dark: dark);
    expect(find.byKey(AppMetricCard.barKey), findsNothing);
  });

  testWidgets('a screen reader hears one label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _card());
    expect(
      find.bySemanticsLabel('Armazenamento, 142 GB, de 256 GB · 114 GB livres'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a large text scale shrinks the reading, never overflows', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _card(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testBothThemes('with onTap the card is a button that answers the tap', (
    tester,
    dark,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpApp(
      tester,
      SizedBox(
        width: 167,
        child: AppMetricCard(
          title: 'Armazenamento',
          icon: Icons.storage,
          value: '142',
          semanticLabel: 'Armazenamento, 142 GB',
          onTap: () => taps++,
        ),
      ),
      dark: dark,
    );
    await tester.tap(find.byType(AppMetricCard));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Armazenamento, 142 GB')),
      matchesSemantics(
        label: 'Armazenamento, 142 GB',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}

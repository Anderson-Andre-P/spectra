import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/widgets/app_top_bar.dart';

Future<void> _pump(
  WidgetTester tester,
  PreferredSizeWidget bar, {
  bool dark = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    home: Scaffold(appBar: bar),
  ),
);

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    final c = dark ? AppColors.dark : AppColors.light;

    testWidgets('brand: the name in primary, with a leading widget ($mode)', (
      tester,
    ) async {
      await _pump(
        tester,
        const AppTopBar(
          title: 'Spectra',
          brand: true,
          leading: Icon(Icons.menu),
        ),
        dark: dark,
      );
      expect(tester.widget<Text>(find.text('Spectra')).style!.color, c.primary);
      expect(find.byIcon(Icons.menu), findsOneWidget);
    });

    testWidgets('back: the title in primary text and a tappable back ($mode)', (
      tester,
    ) async {
      var back = 0;
      await _pump(
        tester,
        AppTopBar(title: 'CPU', showBack: true, onBack: () => back++),
        dark: dark,
      );
      expect(tester.widget<Text>(find.text('CPU')).style!.color, c.textPrimary);
      await tester.tap(find.byIcon(Icons.arrow_back));
      expect(back, 1);
    });

    testWidgets('circleBack: the arrow in a bordered round card, still '
        'tappable ($mode)', (tester) async {
      var back = 0;
      await _pump(
        tester,
        AppTopBar(
          title: 'CPU',
          showBack: true,
          circleBack: true,
          onBack: () => back++,
        ),
        dark: dark,
      );
      final circle = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byIcon(Icons.arrow_back),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final look = circle.decoration as BoxDecoration;
      expect(look.shape, BoxShape.circle);
      expect(look.color, c.card);
      expect((look.border! as Border).top.color, c.border);
      expect(tester.widget<Text>(find.text('CPU')).style!.color, c.textPrimary);
      await tester.tap(find.byIcon(Icons.arrow_back));
      expect(back, 1);
    });
  }
}

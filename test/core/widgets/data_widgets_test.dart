import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';
import 'package:spectra/core/widgets/app_progress_bar.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('progress bar fills its share of the width', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      SizedBox(width: 200.w, child: const AppProgressBar(value: .25)),
      dark: dark,
    );
    final fill = tester.getSize(find.byKey(AppProgressBar.fillKey));
    expect(fill.width, 50);
    expect(fill.height, AppSizes.progressBar);
  });

  testWidgets('progress bar clamps values out of range', (tester) async {
    await pumpApp(
      tester,
      SizedBox(width: 200.w, child: const AppProgressBar(value: 1.7)),
    );
    expect(tester.getSize(find.byKey(AppProgressBar.fillKey)).width, 200);
  });

  testBothThemes('icon box shows its icon in every tone', (tester, dark) async {
    await pumpApp(
      tester,
      Row(
        children: [
          for (final t in AppTone.values)
            AppIconBox(icon: Icons.star_outline, tone: t),
        ],
      ),
      dark: dark,
    );
    expect(
      find.byIcon(Icons.star_outline),
      findsNWidgets(AppTone.values.length),
    );
  });

  testBothThemes('a primary icon box draws its icon in the blue foreground', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, const AppIconBox(icon: Icons.memory), dark: dark);
    final box = tester.widget<Container>(
      find.ancestor(
        of: find.byIcon(Icons.memory),
        matching: find.byType(Container),
      ),
    );
    expect((box.decoration! as BoxDecoration).color, c.primarySubtle);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.memory)).color,
      c.primaryForeground,
    );
  });

  testBothThemes('a solid icon box fills its tone and draws a white icon', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    final solid = {
      AppTone.neutral: c.textMuted,
      AppTone.primary: c.primary,
      AppTone.success: c.successStrong,
      AppTone.alert: c.alertStrong,
      AppTone.danger: c.dangerStrong,
      AppTone.info: c.infoStrong,
    };
    for (final tone in AppTone.values) {
      await pumpApp(
        tester,
        AppIconBox(icon: Icons.memory, tone: tone, solid: true, circle: true),
        dark: dark,
      );
      final box = tester.widget<Container>(
        find.ancestor(
          of: find.byIcon(Icons.memory),
          matching: find.byType(Container),
        ),
      );
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.color, solid[tone], reason: tone.name);
      expect(decoration.shape, BoxShape.circle);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.memory)).color,
        c.onPrimary,
        reason: tone.name,
      );
    }
  });

  testBothThemes('the glyph is half the box unless a size is given', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const Row(
        children: [
          AppIconBox(icon: Icons.memory, size: 28),
          AppIconBox(icon: Icons.star, size: 28, iconSize: 16),
        ],
      ),
      dark: dark,
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.memory)).size, 14);
    expect(tester.widget<Icon>(find.byIcon(Icons.star)).size, 16);
  });
}

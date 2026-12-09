import 'package:material_ui/material_ui.dart';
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
}

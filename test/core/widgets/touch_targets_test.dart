import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_bottom_nav.dart';
import 'package:spectra/core/widgets/app_button.dart';
import 'package:spectra/core/widgets/app_interactive.dart';
import 'package:spectra/core/widgets/app_top_bar.dart';

import '../../helpers/pump_app.dart';

/// A 360 x 800 phone, narrower than the 390 frame: every token is drawn
/// below its design number (×360/390), the 44 touch target is not.
Future<void> _pumpSmall(
  WidgetTester tester,
  Widget body, {
  bool dark = false,
  PreferredSizeWidget? appBar,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The scale is global: put it back for the tests that follow.
  addTearDown(
    () => ScreenUtilPlus.configure(
      data: const MediaQueryData(size: AppScreen.designSize),
      designSize: AppScreen.designSize,
    ),
  );
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: AppScreen.designSize,
      minTextAdapt: true,
      builder: (_, _) => MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          appBar: appBar,
          body: Center(child: body),
        ),
      ),
    ),
  );
}

void _atLeastTarget(Size size) {
  expect(size.width, greaterThanOrEqualTo(AppSizes.minTouchTarget));
  expect(size.height, greaterThanOrEqualTo(AppSizes.minTouchTarget));
}

void main() {
  testBothThemes('a medium button answers to 44 while drawn smaller', (
    tester,
    dark,
  ) async {
    var taps = 0;
    await _pumpSmall(
      tester,
      AppButton(
        label: 'Ok',
        size: AppButtonSize.md,
        expanded: false,
        onPressed: () => taps++,
      ),
      dark: dark,
    );
    // Drawn at the scaled 44 (40.6), below the target.
    expect(AppSizes.buttonMd, lessThan(AppSizes.minTouchTarget));
    final target = tester.getRect(find.byType(AppInteractive));
    _atLeastTarget(target.size);
    _atLeastTarget(tester.getSemantics(find.byType(AppButton)).rect.size);
    // A tap on the target's edge, outside the drawn button, still counts.
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.tapAt(target.topCenter + const Offset(0, 1));
    expect(taps, 2);
  });

  testBothThemes('the back icon button answers to 44', (tester, dark) async {
    await _pumpSmall(
      tester,
      const SizedBox.shrink(),
      dark: dark,
      appBar: const AppTopBar(title: 'Título', showBack: true),
    );
    _atLeastTarget(tester.getSize(find.byType(IconButton)));
  });

  testBothThemes('the bottom bar tabs answer to 44 while drawn smaller', (
    tester,
    dark,
  ) async {
    final tapped = <int>[];
    await _pumpSmall(
      tester,
      AppBottomNav(
        items: const [
          AppBottomNavItem(icon: Icons.space_dashboard, label: 'Dashboard'),
          AppBottomNavItem(icon: Icons.memory, label: 'Hardware'),
        ],
        currentIndex: 0,
        onTap: tapped.add,
      ),
      dark: dark,
    );
    // The pill keeps its drawn (scaled) height.
    expect(
      tester.getSize(find.byKey(const ValueKey('bottom-nav-pill'))).height,
      closeTo(AppSizes.navPill, 1e-9),
    );
    expect(AppSizes.navPill, lessThan(AppSizes.minTouchTarget));
    for (final i in [0, 1]) {
      final tab = find.byKey(ValueKey('bottom-nav-tab-$i'));
      _atLeastTarget(tester.getSize(tab));
      _atLeastTarget(tester.getSemantics(tab).rect.size);
      // The target's top edge, above the drawn pill or icon, still counts.
      await tester.tapAt(tester.getRect(tab).topCenter + const Offset(0, 1));
    }
    expect(tapped, [0, 1]);
  });
}

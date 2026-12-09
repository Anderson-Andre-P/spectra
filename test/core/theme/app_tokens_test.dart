import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/theme/app_typography.dart';

/// The tokens as the app resolves them on a [size] screen: sized by
/// `ScreenUtilPlusInit`, as `App` does.
Future<({double segmentTrack, double navPill, double buttonLg, double gap})>
_tokensOn(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The scale is global: put it back for the tests that follow.
  addTearDown(
    () => ScreenUtilPlus.configure(
      data: const MediaQueryData(size: AppScreen.designSize),
      designSize: AppScreen.designSize,
    ),
  );
  late ({double segmentTrack, double navPill, double buttonLg, double gap})
  read;
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: AppScreen.designSize,
      minTextAdapt: true,
      builder: (_, _) {
        read = (
          segmentTrack: AppSizes.segmentTrack,
          navPill: AppSizes.navPill,
          buttonLg: AppSizes.buttonLg,
          gap: AppSpacing.md,
        );
        return const SizedBox.shrink();
      },
    ),
  );
  return read;
}

void main() {
  test('the design size is the 390 x 844 frame', () {
    expect(AppScreen.designSize, const Size(390, 844));
  });

  testWidgets('a 390 x 844 phone draws the design numbers', (tester) async {
    final t = await _tokensOn(tester, const Size(390, 844));
    expect(t.segmentTrack, 46);
    expect(t.navPill, 44);
    expect(t.buttonLg, 52);
    expect(t.gap, 12);
  });

  testWidgets('heights follow the width, not the height', (tester) async {
    // 412 x 915 (Pixel 8 Pro): ×1.056 across, ×1.084 down.
    final t = await _tokensOn(tester, const Size(412, 915));
    const across = 412 / 390;
    expect(t.segmentTrack, closeTo(46 * across, 1e-9));
    expect(t.navPill, closeTo(44 * across, 1e-9));
    expect(t.buttonLg, closeTo(52 * across, 1e-9));
    expect(t.gap, closeTo(12 * across, 1e-9));
  });

  testWidgets('a tall, narrow phone does not stretch the heights', (
    tester,
  ) async {
    // 360 x 800: taller than the frame's ratio; heights shrink with the width.
    final t = await _tokensOn(tester, const Size(360, 800));
    expect(t.segmentTrack, closeTo(46 * 360 / 390, 1e-9));
    expect(t.navPill, closeTo(44 * 360 / 390, 1e-9));
  });

  testWidgets('the device test sizes are the frame numbers', (tester) async {
    late List<double> sizes;
    tester.view.physicalSize = AppScreen.designSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: AppScreen.designSize,
        minTextAdapt: true,
        builder: (_, _) {
          sizes = [
            AppSizes.testHeader,
            AppSizes.testHeaderButton,
            AppSizes.testActions,
            AppSizes.testActionIcon,
            AppSizes.testRow,
            AppSizes.testRowChevron,
            AppSizes.testHero,
            AppSizes.testResult,
            AppSizes.testHeroIcon,
            AppSizes.testStepIcon,
            AppSizes.testStepCheck,
            AppTypography.testAction.fontSize!,
          ];
          return const SizedBox.shrink();
        },
      ),
    );
    expect(sizes, [60, 40, 76, 24, 60, 18, 140, 120, 56, 24, 16, 15]);
    expect(AppSizes.testActionBorder, 1.5);
    expect(AppSizes.testStepRing, 2);
    expect(AppOpacity.disabledRow, .5);
    expect(AppOpacity.pressedTint, .08);
  });

  test('the display test pattern is pure red, green, blue, white, black', () {
    expect(AppColors.testPattern, const [
      Color(0xFFFF0000),
      Color(0xFF00FF00),
      Color(0xFF0000FF),
      Color(0xFFFFFFFF),
      Color(0xFF000000),
    ]);
  });
}

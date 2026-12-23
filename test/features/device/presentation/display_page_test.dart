import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_level_slider.dart';
import 'package:spectra/features/device/domain/entities/display_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/display_page.dart';
import 'package:spectra/features/device/presentation/widgets/phone_preview.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('labels the refresh rate as fixed or adaptive', () {
    expect(
      DisplayPage.refreshLabel(const DisplayInfo(refreshRateHz: 60)),
      '60 Hz',
    );
    expect(
      DisplayPage.refreshLabel(
        const DisplayInfo(
          refreshRateHz: 120,
          supportedRefreshRatesHz: [60, 90, 120],
        ),
      ),
      '60 – 120 Hz',
    );
    expect(
      DisplayPage.refreshLabel(const DisplayInfo()),
      DeviceStrings.unavailable,
    );
  });

  const full = DisplayInfo(
    widthPx: 1344,
    heightPx: 2992,
    densityDpi: 489,
    xdpi: 489,
    ydpi: 489,
    refreshRateHz: 120,
    supportedRefreshRatesHz: [60, 120],
    hdrTypes: ['hdr10_plus', 'dolby_vision'],
    isWideColorGamut: true,
    brightnessPercent: 68,
    screenTimeoutMs: 30000,
  );

  test('draws the phone with the proportions of its screen', () {
    final size = PhonePreview.frameSize(1344, 2992);
    expect(size.height / size.width, closeTo(2992 / 1344, .01));
    expect(size.height, lessThanOrEqualTo(AppSizes.phoneMaxHeight + .01));
    final wide = PhonePreview.frameSize(1000, 1000);
    expect(wide.width, closeTo(AppSizes.phoneWidth, .01));
  });

  testBothThemes('display shows resolution, density, HDR and size', (
    tester,
    dark,
  ) async {
    const s = DeviceStringsPt();
    await pumpSection<DisplayInfo>(
      tester,
      full,
      DisplayPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(PhonePreview), findsOneWidget);
    expect(find.text('1344 × 2992'), findsOneWidget);
    expect(find.text('1344 px'), findsOneWidget);
    expect(find.text('2992 px'), findsOneWidget);
    expect(find.text('489 dpi · xxxhdpi'), findsOneWidget);
    // The title of the card and the spec tile.
    expect(find.text('60 – 120 Hz'), findsOneWidget);
    expect(find.text('60–120 Hz'), findsOneWidget);
    expect(find.text('HDR10+'), findsOneWidget);
    expect(find.text('Dolby Vision'), findsOneWidget);
    expect(find.text(s.wideGamut), findsOneWidget);
    expect(find.text('6,7 polegadas'), findsOneWidget);
    expect(find.text('6,7″'), findsOneWidget);
    expect(find.text('20:9'), findsOneWidget);
    expect(find.text('68%'), findsOneWidget);
    expect(find.byKey(AppLevelSlider.knobKey), findsOneWidget);
    expect(find.text('30 s'), findsOneWidget);
  });

  testBothThemes('display highlights the refresh rate in use', (
    tester,
    dark,
  ) async {
    await pumpSection<DisplayInfo>(
      tester,
      full,
      DisplayPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byKey(RatePills.selectedKey), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(RatePills.selectedKey),
        matching: find.text('120'),
      ),
      findsOneWidget,
    );
    expect(find.text('60'), findsOneWidget);
  });

  testBothThemes('display omits what the phone does not give', (
    tester,
    dark,
  ) async {
    await pumpSection<DisplayInfo>(
      tester,
      const DisplayInfo(),
      DisplayPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(PhonePreview), findsNothing);
    expect(find.byType(RatePills), findsNothing);
    expect(find.byType(AppLevelSlider), findsNothing);
    expect(find.text(DeviceStrings.unavailable), findsWidgets);
  });

  testBothThemes(
    'display shows the density, the peak and adaptive brightness',
    (tester, dark) async {
      await pumpSection<DisplayInfo>(
        tester,
        const DisplayInfo(
          widthPx: 1000,
          heightPx: 2000,
          xdpi: 400,
          ydpi: 400,
          brightnessPercent: 50,
          adaptiveBrightness: true,
          peakLuminanceNits: 2400,
        ),
        DisplayPage(onBack: () {}),
        dark: dark,
      );
      const s = DeviceStringsPt();
      expect(find.text(s.pixelsPerInch('400')), findsOneWidget);
      expect(find.text(s.peakNits('2.400')), findsOneWidget);
      expect(find.text(s.adaptiveBrightness), findsOneWidget);
      expect(find.text(s.on), findsOneWidget);
    },
  );
}

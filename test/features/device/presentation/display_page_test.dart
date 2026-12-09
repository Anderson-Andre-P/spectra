import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/display_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/pages/display_page.dart';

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

  testBothThemes('display shows resolution, density, HDR and size', (
    tester,
    dark,
  ) async {
    await pumpSection<DisplayInfo>(
      tester,
      const DisplayInfo(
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
      ),
      DisplayPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text('1344 × 2992'), findsOneWidget);
    expect(find.text('489 dpi · xxxhdpi'), findsOneWidget);
    expect(find.text('60 – 120 Hz'), findsOneWidget);
    expect(find.text('HDR10+ · Dolby Vision'), findsOneWidget);
    expect(find.text('6,7 polegadas'), findsOneWidget);
    expect(find.text('20:9'), findsOneWidget);
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('30 s'), findsOneWidget);
  });
}

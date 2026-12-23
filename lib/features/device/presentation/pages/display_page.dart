import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_range_bar.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../domain/entities/display_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';
import '../widgets/phone_preview.dart';

/// The screen: a drawing of the phone, its brightness, the refresh rates it
/// supports and its colour.
class DisplayPage extends StatelessWidget {
  const DisplayPage({super.key, required this.onBack});

  final VoidCallback onBack;

  static String hdrLabel(String type) => switch (type) {
    'hdr10' => 'HDR10',
    'hdr10_plus' => 'HDR10+',
    'dolby_vision' => 'Dolby Vision',
    'hlg' => 'HLG',
    _ => type,
  };

  /// `120 Hz` for a fixed rate, `60 – 120 Hz` when the screen adapts.
  static String refreshLabel(DisplayInfo d) {
    final rate = d.refreshRateHz;
    if (rate == null) return DeviceStrings.unavailable;
    final rates = d.supportedRefreshRatesHz;
    final top = rates.isEmpty ? rate : rates.reduce((a, b) => a > b ? a : b);
    final low = rates.isEmpty ? rate : rates.reduce((a, b) => a < b ? a : b);
    return low < top
        ? '${formatDecimal(low, digits: 0)} – ${formatDecimal(top, digits: 0)} Hz'
        : '${formatDecimal(top, digits: 0)} Hz';
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<DisplayInfo>(
      title: s.display,
      onBack: onBack,
      builder: (context, d, history) {
        final (w, h) = (d.widthPx, d.heightPx);
        final diagonal = d.diagonalInches;
        final brightness = d.brightnessPercent;
        final rate = d.refreshRateHz;
        final rates = {...d.supportedRefreshRatesHz, ?rate}.toList();
        final gamut = d.isWideColorGamut;
        return [
          AppSectionCard(
            title: s.display,
            trailing: diagonal == null
                ? null
                : s.inches(formatDecimal(diagonal)),
            children: [
              if (w != null && h != null)
                PhonePreview(
                  widthPx: w,
                  heightPx: h,
                  widthLabel: s.pixels(w),
                  heightLabel: s.pixels(h),
                  label: rate == null
                      ? null
                      : '${formatDecimal(rate, digits: 0)} Hz',
                ),
            ],
          ),
          if (brightness != null)
            AppSectionCard(
              title: s.brightness,
              trailing: DeviceFormat.percent(brightness),
              children: [
                AppRangeBar(
                  value: brightness / 100,
                  accent: AppAccent.amber,
                  marker: true,
                ),
              ],
            ),
          if (rates.isNotEmpty)
            AppSectionCard(
              title: s.refreshRate,
              trailing: refreshLabel(d),
              children: [
                RatePills(
                  rates: rates,
                  current: rate,
                  format: (r) => formatDecimal(r, digits: 0),
                ),
              ],
            ),
          AppSectionCard(
            title: s.colorGamut,
            children: [
              AppChipWrap(
                chips: [
                  if (gamut != null)
                    AppChip(
                      label: gamut ? s.wideGamut : s.standardGamut,
                      accent: AppAccent.violet,
                    ),
                  if (d.hdrTypes.isEmpty)
                    AppChip(label: s.noHdr)
                  else
                    for (final type in d.hdrTypes)
                      AppChip(label: hdrLabel(type), accent: AppAccent.sky),
                ],
              ),
            ],
          ),
          AppSpecGrid(
            specs: [
              (
                s.resolution,
                w == null || h == null ? DeviceStrings.unavailable : '$w × $h',
              ),
              (
                s.size,
                diagonal == null
                    ? DeviceStrings.unavailable
                    : s.inches(formatDecimal(diagonal)),
              ),
              (
                s.density,
                d.densityDpi == null
                    ? DeviceStrings.unavailable
                    : '${d.densityDpi} dpi · ${d.densityBucket}',
              ),
              (s.aspectRatio, DeviceFormat.text(d.aspectRatio)),
              (s.refreshRate, refreshLabel(d)),
              (
                s.screenTimeout,
                d.screenTimeoutMs == null
                    ? DeviceStrings.unavailable
                    : '${formatDecimal(d.screenTimeoutMs! / 1000, digits: 0)} s',
              ),
            ],
          ),
        ];
      },
    );
  }
}

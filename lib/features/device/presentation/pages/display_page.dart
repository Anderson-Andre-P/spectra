import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_level_slider.dart';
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
        final ppi = d.pixelsPerInch;
        final nits = d.peakLuminanceNits;
        final lowRate = rates.isEmpty ? null : rates.reduce(math.min);
        final highRate = rates.isEmpty ? null : rates.reduce(math.max);
        final adaptive = d.adaptiveBrightness;
        return [
          AppSectionCard(
            title: s.panel,
            trailing: diagonal == null
                ? null
                : s.diagonal(formatDecimal(diagonal)),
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
              if (ppi != null ||
                  d.hdrTypes.isNotEmpty ||
                  nits != null ||
                  (lowRate != null && highRate != null && lowRate < highRate))
                AppChipWrap(
                  chips: [
                    if (ppi != null)
                      AppChip(
                        label: s.pixelsPerInch(formatDecimal(ppi, digits: 0)),
                      ),
                    for (final type in d.hdrTypes)
                      AppChip(label: hdrLabel(type)),
                    if (nits != null)
                      AppChip(
                        label: s.peakNits(formatDecimal(nits, digits: 0)),
                      ),
                    if (lowRate != null &&
                        highRate != null &&
                        lowRate < highRate)
                      AppChip(
                        label: s.refreshRange(
                          formatDecimal(lowRate, digits: 0),
                          formatDecimal(highRate, digits: 0),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          if (brightness != null)
            AppSectionCard(
              title: s.brightness,
              trailing: DeviceFormat.percent(brightness),
              strongTrailing: true,
              children: [
                AppLevelSlider(
                  value: brightness / 100,
                  semanticLabel:
                      '${s.brightness} ${DeviceFormat.percent(brightness)}',
                ),
                if (adaptive != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          s.adaptiveBrightness,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.legendText.copyWith(
                            fontSize: AppTypography.labelMedium.fontSize,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                      AppChip(
                        label: adaptive ? s.on : s.off,
                        accent: adaptive ? AppAccent.emerald : AppAccent.slate,
                      ),
                    ],
                  ),
              ],
            ),
          if (rates.isNotEmpty)
            AppSectionCard(
              title: s.refreshRate,
              trailing: 'Hz',
              children: [
                RatePills(
                  rates: rates,
                  current: rate,
                  format: (r) => formatDecimal(r, digits: 0),
                ),
              ],
            ),
          if (gamut != null)
            AppSectionCard(
              title: s.colorGamut,
              children: [
                AppChipWrap(
                  chips: [
                    AppChip(
                      label: gamut ? s.wideGamut : s.standardGamut,
                      accent: AppAccent.violet,
                    ),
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

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/display_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';

/// The screen: size, density, refresh rate and colour.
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
  Widget build(BuildContext context) => DetailPage<DisplayInfo>(
    title: DeviceStrings.display,
    onBack: onBack,
    builder: (context, d, history) {
      final (w, h) = (d.widthPx, d.heightPx);
      final diagonal = d.diagonalInches;
      return [
        AppInfoRows(
          rows: [
            AppInfoRow(
              DeviceStrings.resolution,
              w == null || h == null ? DeviceStrings.unavailable : '$w × $h',
            ),
            AppInfoRow(
              DeviceStrings.density,
              d.densityDpi == null
                  ? DeviceStrings.unavailable
                  : '${d.densityDpi} dpi · ${d.densityBucket}',
            ),
            AppInfoRow(DeviceStrings.refreshRate, refreshLabel(d)),
            AppInfoRow(
              DeviceStrings.hdr,
              d.hdrTypes.isEmpty
                  ? DeviceStrings.noHdr
                  : d.hdrTypes.map(hdrLabel).join(' · '),
            ),
            AppInfoRow(
              DeviceStrings.size,
              diagonal == null
                  ? DeviceStrings.unavailable
                  : DeviceStrings.inches(formatDecimal(diagonal)),
            ),
            AppInfoRow(
              DeviceStrings.aspectRatio,
              DeviceFormat.text(d.aspectRatio),
            ),
            AppInfoRow(DeviceStrings.colorGamut, switch (d.isWideColorGamut) {
              true => DeviceStrings.wideGamut,
              false => DeviceStrings.standardGamut,
              null => DeviceStrings.unavailable,
            }),
            AppInfoRow(
              DeviceStrings.brightness,
              DeviceFormat.percent(d.brightnessPercent),
            ),
            AppInfoRow(
              DeviceStrings.screenTimeout,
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

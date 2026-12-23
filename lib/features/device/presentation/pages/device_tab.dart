import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../domain/entities/device_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../system_format.dart';
import '../system_strings.dart';
import '../widgets/device_phone_card.dart';
import '../widgets/kv_card.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

/// Model, maker and identifiers.
class DeviceTab extends StatelessWidget {
  const DeviceTab({super.key});

  static String screen(DeviceInfo d) {
    final (w, h) = (d.screenWidthPx, d.screenHeightPx);
    if (w == null || h == null) return DeviceStrings.unavailable;
    return '$w × $h';
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final t = SystemStrings.of(context);
    return SectionView<DeviceInfo>(
      builder: (context, d, _) {
        final fingerprint = d.fingerprint;
        final dpi = d.densityDpi;
        final ram = d.ramBytes;
        return TabList([
          DevicePhoneCard(
            overline: s.yourDevice,
            name: DeviceFormat.text(d.model),
            subtitle: [
              ?d.manufacturerName,
              ?d.codename,
            ].join(' · ').ifEmpty(DeviceStrings.unavailable),
            chips: [?d.socModel, if (ram != null) formatMarketedBytes(ram)],
          ),
          KvCard(
            title: t.identifiers,
            rows: [
              AppInfoRow(s.model, DeviceFormat.text(d.model)),
              AppInfoRow(s.manufacturer, DeviceFormat.text(d.manufacturerName)),
              AppInfoRow(s.brand, DeviceFormat.text(d.brand)),
              AppInfoRow(s.codename, DeviceFormat.text(d.codename)),
              AppInfoRow(s.board, DeviceFormat.text(d.board)),
              AppInfoRow(s.hardware, DeviceFormat.text(d.hardware)),
              AppInfoRow(s.buildType, DeviceFormat.text(d.buildType)),
              AppInfoRow(s.androidId, SystemFormat.masked(d.androidId)),
              AppInfoRow(s.timeZone, DeviceFormat.text(d.timeZone)),
            ],
          ),
          if (fingerprint != null && fingerprint.isNotEmpty)
            AppSectionCard(
              title: t.buildFingerprint,
              children: [_Fingerprint(fingerprint)],
            ),
          AppSpecGrid(
            specs: [
              (s.abis, DeviceFormat.list(d.abis)),
              (t.screen, screen(d)),
              (t.density, dpi == null ? DeviceStrings.unavailable : '$dpi dpi'),
              (s.language, DeviceFormat.text(d.language)),
            ],
          ),
        ]);
      },
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

/// The build fingerprint, selectable, on the track colour.
class _Fingerprint extends StatelessWidget {
  const _Fingerprint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.track,
        borderRadius: AppRadius.brMdPlus,
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: SelectableText(
          text,
          style: AppTypography.chartCaption.copyWith(
            color: c.textSecondary,
            height: 17 / 11.5,
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_metric_tile.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/system_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../system_format.dart';
import '../system_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

/// Android and the state of the system.
class SystemInfoTab extends StatelessWidget {
  const SystemInfoTab({super.key});

  static String bootloader(DeviceStrings s, String? v) => switch (v) {
    'locked' => s.locked,
    'unlocked' => s.unlocked,
    _ => DeviceStrings.unavailable,
  };

  static String selinux(DeviceStrings s, String? v) => switch (v) {
    'enforcing' => s.enforcing,
    'permissive' => s.permissive,
    _ => DeviceStrings.unavailable,
  };

  static String verifiedBoot(SystemStrings s, String? v) => switch (v) {
    'green' => s.bootGreen,
    'yellow' => s.bootYellow,
    'orange' => s.bootOrange,
    'red' => s.bootRed,
    _ => DeviceStrings.unavailable,
  };

  static AppTone verifiedBootTone(String? v) => switch (v) {
    'green' => AppTone.success,
    'yellow' || 'orange' => AppTone.alert,
    'red' => AppTone.danger,
    _ => AppTone.neutral,
  };

  static String encryption(SystemStrings s, String? v) => switch (v) {
    'file' => s.encryptionFile,
    'block' => s.encryptionBlock,
    'none' => s.encryptionNone,
    _ => DeviceStrings.unavailable,
  };

  static AppTone encryptionTone(String? v) => switch (v) {
    'file' || 'block' => AppTone.success,
    'none' => AppTone.danger,
    _ => AppTone.neutral,
  };

  static AppTone selinuxTone(String? v) => switch (v) {
    'enforcing' => AppTone.success,
    'permissive' => AppTone.alert,
    _ => AppTone.neutral,
  };

  static AppTone rootTone(bool? rooted) => switch (rooted) {
    false => AppTone.success,
    true => AppTone.danger,
    null => AppTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final t = SystemStrings.of(context);
    return SectionView<SystemInfo>(
      builder: (context, info, _) {
        final uptime = info.uptime;
        final api = info.apiLevel;
        return TabList([
          AppHeroCard(
            overline: s.androidLabel,
            value: DeviceFormat.text(info.androidVersion),
            detail: api == null
                ? null
                : t.apiLine(api, SystemFormat.androidName(api)),
            tone: AppHeroTone.deepTeal,
            trailing: AppHeroStatBox(
              label: s.securityPatch,
              value: SystemFormat.patch(t, info.securityPatch),
            ),
          ),
          AppMetricTile(
            label: s.uptime,
            value: uptime == null
                ? DeviceStrings.unavailable
                : formatUptime(uptime),
            accent: AppAccent.emerald,
            style: AppMetricTileStyle.list,
          ),
          AppSectionCard(
            title: t.securityTitle,
            children: [
              _SecurityRow(
                label: t.verifiedBoot,
                value: verifiedBoot(t, info.verifiedBoot),
                tone: verifiedBootTone(info.verifiedBoot),
              ),
              _SecurityRow(
                label: t.encryption,
                value: encryption(t, info.encryption),
                tone: encryptionTone(info.encryption),
              ),
              _SecurityRow(
                label: s.selinux,
                value: selinux(s, info.selinux),
                tone: selinuxTone(info.selinux),
              ),
              _SecurityRow(
                label: s.root,
                value: switch (info.isRooted) {
                  true => s.detected,
                  false => s.notDetected,
                  null => DeviceStrings.unavailable,
                },
                tone: rootTone(info.isRooted),
              ),
            ],
          ),
          AppSpecGrid(
            specs: [
              (s.kernel, DeviceFormat.text(info.kernel)),
              (s.build, DeviceFormat.text(info.buildId)),
              (s.bootloader, bootloader(s, info.bootloader)),
              (
                t.playServicesShort,
                DeviceFormat.text(info.playServicesVersion),
              ),
              (s.webView, DeviceFormat.text(info.webViewVersion)),
              (s.apiLevel, api?.toString() ?? DeviceStrings.unavailable),
            ],
          ),
        ]);
      },
    );
  }
}

/// A label on the left, its state as a status pill on the right.
class _SecurityRow extends StatelessWidget {
  const _SecurityRow({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final AppTone tone;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        child: Text(
          label,
          style: AppTypography.rowTitle.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
      ),
      SizedBox(width: AppSpacing.md),
      AppStatusPill(label: value, tone: tone),
    ],
  );
}

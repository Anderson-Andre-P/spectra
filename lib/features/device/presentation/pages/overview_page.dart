import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/device_overview.dart';
import '../device_strings.dart';
import 'battery_page.dart';
import 'thermal_page.dart';
import '../widgets/device_hero_card.dart';
import '../widgets/section_view.dart';
import '../widgets/stat_row.dart';

/// Home tab: the phone and its vital signs.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key, required this.onOpenSettings});

  /// Opens the settings screen from the gear next to the title.
  final VoidCallback onOpenSettings;

  /// `Pixel 8 Pro · Android 15 · ligado há 3 d 14 h`.
  static String subtitle(DeviceStrings s, DeviceOverview o) {
    final uptime = o.system?.uptime;
    return s.homeSubtitle(
      o.device?.model ?? DeviceStrings.unavailable,
      s.android(o.system?.androidVersion ?? DeviceStrings.unavailable),
      uptime == null ? null : formatUptime(uptime),
    );
  }

  /// `Google · husky · Tensor G3 · 9 núcleos`.
  static String heroDetails(DeviceStrings s, DeviceOverview o) {
    final count = o.cpu?.coreCount ?? o.cpu?.cores.length;
    return [
      o.device?.manufacturerName,
      o.device?.codename,
      o.cpu?.chipset,
      count == null ? null : s.cores(count),
    ].whereType<String>().join(' · ');
  }

  static List<String> heroChips(DeviceStrings s, DeviceOverview o) {
    final android = o.system?.androidVersion;
    final api = o.system?.apiLevel;
    final ram = o.memory?.totalBytes;
    return [
      ?(android == null ? null : s.android(android)),
      ?(api == null ? null : s.api(api)),
      ?(ram == null ? null : s.ram(formatMarketedBytes(ram))),
    ];
  }

  static Widget _stat({
    required String label,
    required num? value,
    required String unit,
    required IconData icon,
    String? caption,
    double? progress,
    AppTone tone = AppTone.primary,
    int digits = 0,
  }) => AppStatCard(
    label: label,
    value: value == null
        ? DeviceStrings.unavailable
        : formatDecimal(value, digits: digits),
    unit: value == null ? null : unit,
    caption: caption,
    progress: value == null ? null : progress,
    tone: tone,
    icon: icon,
  );

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SectionView<DeviceOverview>(
          pausable: false,
          builder: (context, o, _) {
            final cpu = o.cpu?.usage;
            final gpu = o.gpu?.usagePercent;
            final battery = o.battery?.levelPercent;
            final temp = o.thermal?.cpuTemperatureC;
            final mem = o.memory;
            final storage = o.storage;
            final ram = mem?.usedBytes == null
                ? null
                : splitBytes(mem!.usedBytes!);
            final used = storage?.usedBytes == null
                ? null
                : splitBytes(storage!.usedBytes!);
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.x2l,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DeviceStrings.appName,
                        style: AppTypography.heading.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: s.settings,
                      icon: Icon(
                        Icons.settings_outlined,
                        size: AppSizes.iconTopBar,
                        color: c.textPrimary,
                      ),
                      onPressed: onOpenSettings,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle(s, o),
                  style: AppTypography.caption.copyWith(color: c.textMuted),
                ),
                SizedBox(height: AppSpacing.lg),
                DeviceHeroCard(
                  name: o.device?.model ?? DeviceStrings.unavailable,
                  details: heroDetails(s, o),
                  chips: heroChips(s, o),
                ),
                SizedBox(height: AppSpacing.md),
                StatRow(
                  children: [
                    _stat(
                      label: s.cpu,
                      icon: Icons.memory,
                      value: cpu,
                      unit: '%',
                      caption: o.cpu?.chipset,
                      progress: cpu == null ? null : cpu / 100,
                    ),
                    AppStatCard(
                      label: s.ramLabel,
                      icon: Icons.sd_card,
                      value: ram?.$1 ?? DeviceStrings.unavailable,
                      unit: ram?.$2,
                      caption: mem?.totalBytes == null
                          ? null
                          : s.ofTotal(formatMarketedBytes(mem!.totalBytes!)),
                      progress: mem?.usedRatio,
                      tone: AppTone.success,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                StatRow(
                  children: [
                    _stat(
                      label: s.battery,
                      icon: Icons.battery_std,
                      value: battery,
                      unit: '%',
                      caption: o.battery == null
                          ? null
                          : BatteryPage.statusLabel(s, o.battery!.status),
                      progress: battery == null ? null : battery / 100,
                      tone: AppTone.success,
                    ),
                    _stat(
                      label: s.temperature,
                      icon: Icons.thermostat,
                      value: temp,
                      unit: '°C',
                      caption: s.cpu,
                      progress: temp == null ? null : (temp / 80).clamp(0, 1),
                      tone: temp == null
                          ? AppTone.neutral
                          : ThermalPage.toneFor(temp),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                StatRow(
                  children: [
                    AppStatCard(
                      label: s.storage,
                      icon: Icons.storage,
                      value: used?.$1 ?? DeviceStrings.unavailable,
                      unit: used?.$2,
                      caption: storage?.totalBytes == null
                          ? null
                          : s.ofTotal(
                              formatMarketedBytes(storage!.totalBytes!),
                            ),
                      progress: storage?.usedRatio,
                    ),
                    _stat(
                      label: s.gpu,
                      icon: Icons.developer_board,
                      value: gpu,
                      unit: '%',
                      caption: o.gpu?.renderer,
                      progress: gpu == null ? null : gpu / 100,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

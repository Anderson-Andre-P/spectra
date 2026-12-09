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
  const OverviewPage({super.key});

  /// `Pixel 8 Pro · Android 15 · ligado há 3 d 14 h`.
  static String subtitle(DeviceOverview o) {
    final uptime = o.system?.uptime;
    return DeviceStrings.homeSubtitle(
      o.device?.model ?? DeviceStrings.unavailable,
      DeviceStrings.android(
        o.system?.androidVersion ?? DeviceStrings.unavailable,
      ),
      uptime == null ? null : formatUptime(uptime),
    );
  }

  /// `Google · husky · Tensor G3 · 9 núcleos`.
  static String heroDetails(DeviceOverview o) {
    final count = o.cpu?.coreCount ?? o.cpu?.cores.length;
    return [
      o.device?.manufacturerName,
      o.device?.codename,
      o.cpu?.chipset,
      count == null ? null : DeviceStrings.cores(count),
    ].whereType<String>().join(' · ');
  }

  static List<String> heroChips(DeviceOverview o) {
    final android = o.system?.androidVersion;
    final api = o.system?.apiLevel;
    final ram = o.memory?.totalBytes;
    return [
      ?(android == null ? null : DeviceStrings.android(android)),
      ?(api == null ? null : DeviceStrings.api(api)),
      ?(ram == null ? null : DeviceStrings.ram(formatMarketedBytes(ram))),
    ];
  }

  static Widget _stat({
    required String label,
    required num? value,
    required String unit,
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
  );

  @override
  Widget build(BuildContext context) {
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
                Text(
                  DeviceStrings.appName,
                  style: AppTypography.heading.copyWith(color: c.textPrimary),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle(o),
                  style: AppTypography.caption.copyWith(color: c.textMuted),
                ),
                SizedBox(height: AppSpacing.lg),
                DeviceHeroCard(
                  name: o.device?.model ?? DeviceStrings.unavailable,
                  details: heroDetails(o),
                  chips: heroChips(o),
                ),
                SizedBox(height: AppSpacing.md),
                StatRow(
                  children: [
                    _stat(
                      label: DeviceStrings.cpu,
                      value: cpu,
                      unit: '%',
                      caption: o.cpu?.chipset,
                      progress: cpu == null ? null : cpu / 100,
                    ),
                    AppStatCard(
                      label: DeviceStrings.ramLabel,
                      value: ram?.$1 ?? DeviceStrings.unavailable,
                      unit: ram?.$2,
                      caption: mem?.totalBytes == null
                          ? null
                          : DeviceStrings.ofTotal(
                              formatMarketedBytes(mem!.totalBytes!),
                            ),
                      progress: mem?.usedRatio,
                      tone: AppTone.success,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                StatRow(
                  children: [
                    _stat(
                      label: DeviceStrings.battery,
                      value: battery,
                      unit: '%',
                      caption: o.battery == null
                          ? null
                          : BatteryPage.statusLabel(o.battery!.status),
                      progress: battery == null ? null : battery / 100,
                      tone: AppTone.success,
                    ),
                    _stat(
                      label: DeviceStrings.temperature,
                      value: temp,
                      unit: '°C',
                      caption: DeviceStrings.cpu,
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
                      label: DeviceStrings.storage,
                      value: used?.$1 ?? DeviceStrings.unavailable,
                      unit: used?.$2,
                      caption: storage?.totalBytes == null
                          ? null
                          : DeviceStrings.ofTotal(
                              formatMarketedBytes(storage!.totalBytes!),
                            ),
                      progress: storage?.usedRatio,
                    ),
                    _stat(
                      label: DeviceStrings.gpu,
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

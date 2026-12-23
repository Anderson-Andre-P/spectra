import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_dot_legend.dart';
import '../../../../core/widgets/app_delta_bars.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_ring_gauge.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../application/section_bloc.dart';
import '../../domain/entities/battery_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/battery_glyph.dart';
import '../widgets/detail_page.dart';

/// Battery: the level, the current it draws or takes, its health and the
/// electrical readings.
class BatteryPage extends StatelessWidget {
  const BatteryPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// The charging state in words.
  static String statusLabel(DeviceStrings s, String? status) =>
      switch (status) {
        'charging' => s.charging,
        'discharging' => s.discharging,
        'full' => s.full,
        'not_charging' => s.notCharging,
        _ => s.unknown,
      };

  static String healthLabel(DeviceStrings s, String? health) =>
      switch (health) {
        'good' => s.healthGood,
        'overheat' => s.healthOverheat,
        'dead' => s.healthDead,
        'over_voltage' => s.healthOverVoltage,
        'failure' => s.healthFailure,
        'cold' => s.healthCold,
        _ => s.unknown,
      };

  static String pluggedLabel(DeviceStrings s, String? plugged) =>
      switch (plugged) {
        'ac' => s.pluggedAc,
        'usb' => s.pluggedUsb,
        'wireless' => s.pluggedWireless,
        'none' => s.notPlugged,
        _ => DeviceStrings.unavailable,
      };

  /// Time to empty (discharging) or to full (charging), from the charge
  /// left and the current now (or the platform's estimate to full); `null` when the phone gives neither, the
  /// current is nil or it is idle. Nothing past a day is believable.
  static Duration? timeLeft(BatteryInfo b) {
    // While charging the platform's own estimate beats ours.
    final platformMs = b.chargeTimeRemainingMs;
    if (b.status == 'charging' && platformMs != null) {
      final hours = platformMs / Duration.millisecondsPerHour;
      return hours > 0 && hours <= 24
          ? Duration(milliseconds: platformMs)
          : null;
    }
    final (counter, current) = (b.chargeCounterUah, b.currentUa);
    if (counter == null || current == null || current == 0) return null;
    final microamps = current.abs();
    final double hours;
    switch (b.status) {
      case 'discharging':
        hours = counter / microamps;
      case 'charging':
        final full = b.chargeFullUah;
        if (full == null || full <= counter) return null;
        hours = (full - counter) / microamps;
      default:
        return null;
    }
    if (!hours.isFinite || hours <= 0 || hours > 24) return null;
    return Duration(minutes: (hours * 60).round());
  }

  /// The current a full half of the plot stands for at least, in µA: 2 A.
  static const _fullScaleMicroamps = 2000000.0;

  static String _milliamps(int? microamps) => microamps == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(microamps / 1000, digits: 0)} mA';

  static String _milliampHours(int? mah) => mah == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(mah, digits: 0)} mAh';

  static bool _hasPlot(List<double?> lane) =>
      lane.length > 1 && lane.any((v) => v != null);

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<BatteryInfo>(
      title: s.battery,
      onBack: onBack,
      builder: (context, b, history) {
        final level = b.levelPercent;
        final power = b.powerWatts;
        final left = timeLeft(b);
        final healthPercent = b.healthPercent;
        final voltage = b.voltageMv;
        final temp = b.temperatureC;
        final lanes = context.select(
          (SectionBloc<BatteryInfo> bloc) => bloc.state.lanes,
        );
        final current = lanes.isEmpty ? const <double?>[] : lanes.first;
        return [
          AppHeroCard(
            overline: s.battery,
            value: level == null
                ? DeviceStrings.unavailable
                : formatDecimal(level, digits: 0),
            unit: level == null ? null : '%',
            detail: [
              statusLabel(s, b.status),
              if (power != null) '${formatDecimal(power)} W',
            ].join(' · '),
            detailStrong: left == null
                ? null
                : b.status == 'charging'
                ? s.timeToFull(formatUptime(left))
                : s.timeRemaining(formatUptime(left)),
            large: true,
            tone: AppHeroTone.emerald,
            trailing: BatteryGlyph(level: level),
          ),
          if (_hasPlot(current))
            AppSectionCard(
              title: s.current,
              trailing: _milliamps(b.currentUa),
              children: [
                AppDeltaBars(
                  values: current,
                  minScale: _fullScaleMicroamps,
                  height: AppSizes.chartDelta,
                  semanticLabel: '${s.current} ${_milliamps(b.currentUa)}',
                ),
                AppDotLegend(
                  entries: [
                    (AppAccent.amber, s.dischargeLegend),
                    (AppAccent.green, s.chargeLegend),
                  ],
                ),
              ],
            ),
          AppSectionCard(
            title: s.healthShort,
            trailing: healthLabel(s, b.health),
            children: [
              Row(
                children: [
                  if (healthPercent != null) ...[
                    AppRingGauge(
                      value: healthPercent / 100,
                      label: DeviceFormat.percent(healthPercent),
                      accent: AppAccent.green,
                      size: AppSizes.ringGaugeLarge,
                      strokeWidth: AppSizes.ringGaugeLargeStroke,
                      roundCap: false,
                    ),
                    SizedBox(width: AppSpacing.lg),
                  ],
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _Mini(
                              s.capacityShort,
                              _milliampHours(b.currentCapacityMah),
                            ),
                            _Mini(
                              s.designShort,
                              _milliampHours(b.designCapacityMah),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.mdPlus),
                        Row(
                          children: [
                            _Mini(
                              s.cycles,
                              b.cycleCount?.toString() ??
                                  DeviceStrings.unavailable,
                            ),
                            _Mini(
                              s.voltage,
                              voltage == null
                                  ? DeviceStrings.unavailable
                                  : '${formatDecimal(voltage / 1000, digits: 2)} V',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          AppSpecGrid(
            specs: [
              (s.technology, DeviceFormat.text(b.technology)),
              (
                s.temperature,
                DeviceFormat.celsius(
                  temp,
                  digits: temp != null && temp % 1 == 0 ? 0 : 1,
                ),
              ),
              (s.charger, pluggedLabel(s, b.plugged)),
              (
                s.power,
                power == null
                    ? DeviceStrings.unavailable
                    : '${formatDecimal(power)} W',
              ),
            ],
          ),
        ];
      },
    );
  }
}

/// A small labelled figure of the health card.
class _Mini extends StatelessWidget {
  const _Mini(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.miniLabel.copyWith(color: c.textMuted),
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.specValue.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}

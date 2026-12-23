import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/common_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/section_state.dart';
import '../../application/sensors_bloc.dart';
import '../../domain/entities/sensors_info.dart';
import '../device_strings.dart';
import '../widgets/sensor_row.dart';

/// What the page knows about a sensor: its key, label, unit, the digits its
/// readings need, its icon and its accent.
typedef _Sensor = (
  String key,
  String label,
  String unit,
  int digits,
  IconData icon,
  AppAccent accent,
);

List<_Sensor> _sensors(DeviceStrings s) => [
  (
    'accelerometer',
    s.accelerometer,
    'm/s²',
    2,
    Icons.vibration,
    AppAccent.blue,
  ),
  (
    'gyroscope',
    s.gyroscope,
    'rad/s',
    2,
    Icons.screen_rotation,
    AppAccent.violet,
  ),
  ('magnetometer', s.magnetometer, 'µT', 0, Icons.explore, AppAccent.indigo),
  ('light', s.light, 'lx', 0, Icons.light_mode, AppAccent.amber),
  ('proximity', s.proximity, 'cm', 1, Icons.sensors, AppAccent.emerald),
  ('barometer', s.barometer, 'hPa', 1, Icons.compress, AppAccent.sky),
  (
    'ambientTemperature',
    s.ambientTemperature,
    '°C',
    1,
    Icons.thermostat,
    AppAccent.orange,
  ),
  ('gravity', s.gravity, 'm/s²', 1, Icons.arrow_downward, AppAccent.gray),
  ('stepCounter', s.steps, '', 0, Icons.directions_walk, AppAccent.slate),
];

/// Sensors tab: the live reading of each sensor the phone has.
class SensorsPage extends StatelessWidget {
  const SensorsPage({super.key});

  /// `0,02 · 0,12 · 9,81 m/s²`.
  static String reading(List<double>? values, String unit, int digits) {
    if (values == null || values.isEmpty) return DeviceStrings.unavailable;
    final text = values
        .map((v) => formatDecimal(v, digits: digits))
        .join(' · ');
    return unit.isEmpty ? text : '$text $unit';
  }

  /// The sensors the phone has, in the order the page lists them.
  static List<({String key, String label})> available(
    DeviceStrings s,
    SensorsInfo info,
  ) => [
    for (final (key, label, _, _, _, _) in _sensors(s))
      if (info.available.contains(key)) (key: key, label: label),
  ];

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppVisibilityListener(
          onVisibilityChanged: (visible) => context.read<SensorsBloc>().add(
            visible ? const SensorsResumed() : const SensorsPaused(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Text(
                  s.sensors,
                  style: AppTypography.heading.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: BlocBuilder<SensorsBloc, SensorsState>(
                  builder: (context, state) {
                    final info = state.info;
                    if (info == null) {
                      return state.status == SectionStatus.failure
                          ? AppErrorView(
                              title: s.errorTitle,
                              message: switch (state.failure) {
                                final f? => CommonStrings.of(
                                  context,
                                ).failure(f),
                                null => s.noReading,
                              },
                              retryLabel: s.retry,
                              onRetry: () => context.read<SensorsBloc>().add(
                                const SensorsStarted(),
                              ),
                            )
                          : const AppLoadingView();
                    }
                    return ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.xs,
                        AppSpacing.xl,
                        AppSpacing.x2l,
                      ),
                      children: [
                        _SensorsHero(info: info),
                        SizedBox(height: AppSpacing.md),
                        AppSectionCard(
                          title: s.liveReadings,
                          children: [
                            for (final (key, label, unit, digits, icon, accent)
                                in _sensors(s))
                              if (info.available.contains(key))
                                SensorRow(
                                  name: label,
                                  detail: unit.isEmpty ? null : unit,
                                  reading: reading(
                                    state.readings[key],
                                    unit,
                                    digits,
                                  ),
                                  icon: icon,
                                  accent: accent,
                                  history: state.history[key] ?? const [],
                                ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The count of sensors the phone has and a few of their names.
class _SensorsHero extends StatelessWidget {
  const _SensorsHero({required this.info});

  final SensorsInfo info;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final names = SensorsPage.available(s, info);
    final total = info.total;
    return AppHeroCard(
      overline: s.sensors,
      value: '${names.length}',
      unit: s.sensorsAvailable,
      liveLabel: s.live,
      tone: AppHeroTone.teal,
      detail: [
        names.take(3).map((n) => n.label).join(' · '),
        if (total != null) '${s.totalSensors}: $total',
      ].where((line) => line.isNotEmpty).join('\n'),
    );
  }
}

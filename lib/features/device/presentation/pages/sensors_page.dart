import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/common_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/section_state.dart';
import '../../application/sensors_bloc.dart';
import '../../domain/entities/sensors_info.dart';
import '../device_strings.dart';

/// A sensor's label, its unit and the digits its readings need.
typedef _Sensor = (String key, String label, String unit, int digits);

List<_Sensor> _sensors(DeviceStrings s) => [
  ('accelerometer', s.accelerometer, 'm/s²', 2),
  ('gyroscope', s.gyroscope, 'rad/s', 2),
  ('magnetometer', s.magnetometer, 'µT', 0),
  ('light', s.light, 'lx', 0),
  ('proximity', s.proximity, 'cm', 1),
  ('barometer', s.barometer, 'hPa', 1),
  ('ambientTemperature', s.ambientTemperature, '°C', 1),
  ('gravity', s.gravity, 'm/s²', 1),
  ('stepCounter', s.steps, '', 0),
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

  /// A row per sensor the phone has, then the total.
  static List<AppInfoRow> rows(
    DeviceStrings s,
    SensorsInfo info,
    SensorReadings readings,
  ) => [
    for (final (key, label, unit, digits) in _sensors(s))
      if (info.available.contains(key))
        AppInfoRow(label, reading(readings[key], unit, digits)),
    AppInfoRow(
      s.totalSensors,
      info.total?.toString() ?? DeviceStrings.unavailable,
    ),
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
                        AppInfoRows(rows: rows(s, info, state.readings)),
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

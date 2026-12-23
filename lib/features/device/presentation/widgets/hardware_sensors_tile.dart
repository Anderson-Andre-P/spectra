import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_metric_tile.dart';
import '../../../../core/widgets/app_sparkline.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/sensors_bloc.dart';
import '../device_strings.dart';

/// The sensors tile of the hardware list: how many sensors the phone has
/// and the last readings of the accelerometer as a line. Reads the
/// [SensorsBloc] above it and pauses it while the list is not seen.
class HardwareSensorsTile extends StatelessWidget {
  const HardwareSensorsTile({super.key, required this.onTap});

  final VoidCallback onTap;

  static const tileKey = ValueKey('hardware-sensors-tile');

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => context.read<SensorsBloc>().add(
        visible ? const SensorsResumed() : const SensorsPaused(),
      ),
      child: BlocBuilder<SensorsBloc, SensorsState>(
        builder: (context, state) {
          final total = state.info?.total ?? state.info?.available.length;
          final points = state.history['accelerometer'] ?? const <double>[];
          return AppMetricTile(
            key: tileKey,
            style: AppMetricTileStyle.list,
            label: s.sensors,
            value: total == null ? DeviceStrings.unavailable : '$total',
            accent: AppAccent.emerald,
            visual: points.length < 2
                ? null
                : AppSparkline(
                    points: points,
                    accent: AppAccent.emerald,
                    width: double.infinity,
                    curved: true,
                  ),
            caption: total == null ? null : s.sensorsActive(total),
            onTap: onTap,
          );
        },
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/sensors_bloc.dart';
import '../device_strings.dart';

/// The Home's motion tile: the accelerometer's three axes as live bars, each
/// as long as the pull along it. Reads the [SensorsBloc] above it and
/// pauses it while the Home is not seen. A phone without an accelerometer
/// shows empty bars and says so.
class DashboardMotionTile extends StatelessWidget {
  const DashboardMotionTile({super.key, this.onTap});

  final VoidCallback? onTap;

  static const barKey = ValueKey('dashboard-motion-bar');

  /// The pull that fills a bar: a little over one g.
  static const fullScale = 12.0;

  /// How full the bar of an axis is, 0 to 1; `null` without a reading.
  static double? fill(List<double>? axes, int axis) =>
      axes == null || axis >= axes.length
      ? null
      : (axes[axis].abs() / fullScale).clamp(0.0, 1.0);

  static const _axes = [
    ('X', AppAccent.indigo),
    ('Y', AppAccent.sky),
    ('Z', AppAccent.emerald),
  ];

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => context.read<SensorsBloc>().add(
        visible ? const SensorsResumed() : const SensorsPaused(),
      ),
      child: BlocBuilder<SensorsBloc, SensorsState>(
        builder: (context, state) {
          final axes = state.readings['accelerometer'];
          final has = state.info?.available.contains('accelerometer');
          final caption = has == false
              ? s.noReading
              : '${s.accelerometer} · ${s.live.toLowerCase()}';
          final body = Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.motion.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(color: c.textMuted),
                ),
                SizedBox(height: AppSpacing.md),
                for (final (i, (name, accent)) in _axes.indexed) ...[
                  if (i > 0) SizedBox(height: AppSpacing.smPlus),
                  Row(
                    children: [
                      SizedBox(
                        width: AppSizes.axisName,
                        child: Text(
                          name,
                          style: AppTypography.coreIndex.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _Bar(
                          key: barKey,
                          value: fill(axes, i),
                          color: c.accent(accent),
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: AppSpacing.sm),
                Text(
                  caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.chartCaption.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          );
          return Semantics(
            container: true,
            button: onTap != null,
            label: '${s.motion}, $caption',
            excludeSemantics: true,
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadius.brXl,
                boxShadow: context.shadows.elev1,
              ),
              child: Material(
                color: c.card,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.brXl,
                  side: BorderSide(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: onTap == null
                    ? body
                    : InkWell(onTap: onTap, child: body),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.value, required this.color});

  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brFull,
    child: SizedBox(
      height: AppSizes.motionBar,
      child: ColoredBox(
        color: context.colors.track,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: value ?? 0,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppRadius.brFull,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

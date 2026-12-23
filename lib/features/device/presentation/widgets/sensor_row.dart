import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_sparkline.dart';

/// One live sensor: a tinted square with a dot, its name and model, a
/// sparkline of the recent readings and the reading now.
class SensorRow extends StatelessWidget {
  const SensorRow({
    super.key,
    required this.name,
    required this.reading,
    required this.accent,
    required this.history,
    this.detail,
  });

  final String name;
  final String? detail;

  /// The reading now, already worded (`320 lx`), or the dash.
  final String reading;
  final AppAccent accent;

  /// The recent readings, oldest first; no line is drawn under two points.
  final List<double> history;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final detail = this.detail;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.accentTint(accent),
            borderRadius: AppRadius.brMdPlus,
          ),
          child: SizedBox.square(
            dimension: AppSizes.sensorIcon,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent(accent),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: AppSizes.sensorDot),
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.smPlus),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  name,
                  maxLines: 1,
                  style: AppTypography.sensorName.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.chartCaption.copyWith(
                    color: c.textMuted,
                  ),
                ),
            ],
          ),
        ),
        if (history.length > 1) ...[
          SizedBox(width: AppSpacing.smPlus),
          AppSparkline(
            points: history,
            accent: accent,
            width: AppSizes.sensorSparklineWidth,
            curved: true,
          ),
        ],
        SizedBox(width: AppSpacing.smPlus),
        // A fixed column, so every sparkline ends at the same place.
        SizedBox(
          width: AppSizes.sensorReading,
          child: Text(
            reading,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppTypography.zoneLabel.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}

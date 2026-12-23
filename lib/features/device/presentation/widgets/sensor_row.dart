import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_sparkline.dart';

/// One live sensor: a tinted square with its icon, its name and unit, a
/// sparkline of the recent readings and the reading now.
class SensorRow extends StatelessWidget {
  const SensorRow({
    super.key,
    required this.name,
    required this.reading,
    required this.icon,
    required this.accent,
    required this.history,
    this.detail,
  });

  final String name;
  final String? detail;

  /// The reading now, already worded (`320 lx`), or the dash.
  final String reading;
  final IconData icon;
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
            borderRadius: AppRadius.brLg,
          ),
          child: SizedBox.square(
            dimension: AppSizes.sensorIcon,
            child: Icon(icon, size: AppSizes.icon, color: c.accent(accent)),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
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
          SizedBox(width: AppSpacing.sm),
          AppSparkline(points: history, accent: accent),
        ],
        SizedBox(width: AppSpacing.sm),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: AppSizes.sensorReading),
          child: Text(
            reading,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppTypography.labelMedium.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}

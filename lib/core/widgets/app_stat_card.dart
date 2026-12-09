import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';
import 'app_icon_box.dart';
import 'app_progress_bar.dart';

/// A live reading as a tile: the label in caps with a tone badge, the value
/// with its unit, a caption and a bar. The [tone] fills the icon's solid
/// badge (white glyph) and colours the bar (primary for load, success for
/// good, alert/danger for heat).
class AppStatCard extends StatelessWidget {
  const AppStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.progress,
    this.tone = AppTone.primary,
    this.icon = Icons.show_chart,
  });

  final String label;
  final String value;
  final String? unit;
  final String? caption;

  /// 0 to 1; no bar when `null`.
  final double? progress;
  final AppTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.toneForeground(tone);
    final caption = this.caption;
    final unit = this.unit;
    final progress = this.progress;
    return MergeSemantics(
      child: AppCard(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.overline.copyWith(color: c.textMuted),
                  ),
                ),
                AppIconBox(
                  icon: icon,
                  tone: tone,
                  solid: true,
                  size: AppSizes.statBadge,
                  borderRadius: AppRadius.brSm,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Text.rich(
              TextSpan(
                text: value,
                style: AppTypography.metricLg.copyWith(color: c.textPrimary),
                children: [
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: AppTypography.caption.copyWith(color: c.textMuted),
                    ),
                ],
              ),
            ),
            if (caption != null) ...[
              SizedBox(height: AppSpacing.xxs),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(color: c.textMuted),
              ),
            ],
            if (progress != null) ...[
              SizedBox(height: AppSpacing.sm),
              AppProgressBar(value: progress, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';
import 'app_tone.dart';

export 'app_tone.dart';

/// The "Cartão de métrica": the [title] in caps with the [icon] in the
/// [tone] at its end, the [value] with its [unit], a [caption] and a bar
/// filled to [progress] (0 to 1; no bar when `null`). A reading that does
/// not change over time, beside the chart cards of the Home. A screen
/// reader hears [semanticLabel] only; with [onTap] the card is a button.
class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    super.key,
    required this.title,
    required this.icon,
    this.tone = AppTone.primary,
    required this.value,
    this.unit,
    this.caption,
    this.progress,
    required this.semanticLabel,
    this.onTap,
  });

  /// The bar's track, and its filled part.
  static const barKey = ValueKey('app-metric-card-bar');
  static const fillKey = ValueKey('app-metric-card-fill');

  final String title;
  final IconData icon;
  final AppTone tone;
  final String value;
  final String? unit;
  final String? caption;
  final double? progress;
  final String semanticLabel;

  /// Makes the card a button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gap = SizedBox(height: AppSpacing.xsPlus);
    final unit = this.unit;
    final caption = this.caption;
    final progress = this.progress;
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: AppCard(
        onTap: onTap,
        // The frame's 14 sits inside the 1px border.
        padding: EdgeInsets.all(AppSpacing.mdPlus + AppSizes.hairline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.metricTitle.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ),
                Icon(icon, size: AppSizes.metricIcon, color: c.toneSolid(tone)),
              ],
            ),
            gap,
            // A long reading or a large text scale shrinks the line, never
            // overflows the card.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: AppTypography.chartValue.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                  if (unit != null) ...[
                    SizedBox(width: AppSpacing.xxsPlus),
                    Text(
                      unit,
                      style: AppTypography.chartUnit.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (caption != null) ...[
              gap,
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.chartCaption.copyWith(color: c.textMuted),
              ),
            ],
            if (progress != null) ...[
              gap,
              ClipRRect(
                key: barKey,
                borderRadius: AppRadius.brFull,
                child: SizedBox(
                  height: AppSizes.metricBar,
                  child: ColoredBox(
                    color: c.toneBackground(tone),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        key: fillKey,
                        widthFactor: progress.clamp(0, 1).toDouble(),
                        heightFactor: 1,
                        child: ColoredBox(color: c.toneSolid(tone)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

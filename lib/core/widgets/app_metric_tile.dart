import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Half-width tile of a hardware page: a label led by a dot in the
/// [accent] colour, the big [value] with its [unit], an optional [visual]
/// (a bar, a sparkline...) and a [caption]. With [onTap] the tile is a
/// button. All copy comes from the caller.
class AppMetricTile extends StatelessWidget {
  const AppMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.accent = AppAccent.blue,
    this.visual,
    this.caption,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final String value;
  final String? unit;
  final AppAccent accent;
  final Widget? visual;
  final String? caption;
  final VoidCallback? onTap;
  final String? semanticLabel;

  static const dotKey = ValueKey('app-metric-tile-dot');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unit = this.unit;
    final visual = this.visual;
    final caption = this.caption;
    final body = Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              DecoratedBox(
                key: dotKey,
                decoration: BoxDecoration(
                  color: c.accent(accent),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: AppSizes.tileDot),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(color: c.textMuted),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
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
                  style: AppTypography.tileValue.copyWith(color: c.textPrimary),
                ),
                if (unit != null) ...[
                  SizedBox(width: AppSpacing.xxsPlus),
                  Text(
                    unit,
                    style: AppTypography.tileUnit.copyWith(color: c.textMuted),
                  ),
                ],
              ],
            ),
          ),
          if (visual != null) ...[SizedBox(height: AppSpacing.sm), visual],
          if (caption != null) ...[
            SizedBox(height: AppSpacing.sm),
            Text(
              caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.chartCaption.copyWith(color: c.textMuted),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brLgPlus,
          boxShadow: context.shadows.elev1,
        ),
        child: Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brLgPlus,
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? body : InkWell(onTap: onTap, child: body),
        ),
      ),
    );
  }
}

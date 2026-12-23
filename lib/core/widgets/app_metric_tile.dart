import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// How an [AppMetricTile] is drawn.
enum AppMetricTileStyle {
  /// A dotted label, the number and its small unit.
  standard,

  /// A tile of the hardware list: the unit in the number's style.
  list,

  /// The CPU's row of the hardware list: the label over a [headline] on the
  /// left, the number on the right.
  wide,

  /// A tile of the Home: a bare label, a large number, a small unit.
  dashboard,
}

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
    this.headline,
    this.style = AppMetricTileStyle.standard,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final String value;
  final String? unit;
  final AppAccent accent;
  final Widget? visual;
  final String? caption;

  /// The line under the label of a [AppMetricTileStyle.wide] tile.
  final String? headline;
  final AppMetricTileStyle style;
  final VoidCallback? onTap;
  final String? semanticLabel;

  static const dotKey = ValueKey('app-metric-tile-dot');

  bool get _dotted => style != AppMetricTileStyle.dashboard;

  BorderRadius get _radius => switch (style) {
    AppMetricTileStyle.standard => AppRadius.brLgPlus,
    AppMetricTileStyle.wide => AppRadius.brX2l,
    AppMetricTileStyle.list || AppMetricTileStyle.dashboard => AppRadius.brXl,
  };

  Widget _label(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        if (_dotted) ...[
          DecoratedBox(
            key: dotKey,
            decoration: BoxDecoration(
              color: c.accent(accent),
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: AppSizes.tileDot),
          ),
          SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tileLabel.copyWith(color: c.textMuted),
          ),
        ),
      ],
    );
  }

  Widget _reading(BuildContext context) {
    final c = context.colors;
    final unit = this.unit;
    final (valueStyle, unitStyle) = switch (style) {
      AppMetricTileStyle.standard => (
        AppTypography.tileValue,
        AppTypography.tileUnit,
      ),
      AppMetricTileStyle.list => (
        AppTypography.listValue,
        AppTypography.listValue,
      ),
      AppMetricTileStyle.wide => (
        AppTypography.listValueWide,
        AppTypography.listValueWide,
      ),
      AppMetricTileStyle.dashboard => (
        AppTypography.dashboardValue,
        AppTypography.dashboardUnit,
      ),
    };
    final inline =
        style == AppMetricTileStyle.list || style == AppMetricTileStyle.wide;
    // "82%" and "41°C" hug their sign, "142 GB" keeps a space.
    final tight = unit == '%' || unit == '°C';
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value, style: valueStyle.copyWith(color: c.textPrimary)),
          if (unit != null) ...[
            SizedBox(
              width: inline ? (tight ? 0 : AppSpacing.xs) : AppSpacing.xxsPlus,
            ),
            Text(
              unit,
              style: unitStyle.copyWith(
                color: inline ? c.textPrimary : c.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final visual = this.visual;
    final caption = this.caption;
    final headline = this.headline;
    final wide = style == AppMetricTileStyle.wide;
    final gap = style == AppMetricTileStyle.standard
        ? AppSpacing.sm
        : wide
        ? AppSpacing.md
        : AppSpacing.sm;
    final captionStyle = AppTypography.chartCaption.copyWith(
      color: c.textMuted,
    );
    final children = wide
        ? [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _label(context),
                      if (headline != null) ...[
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          headline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.listHeadline.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                _reading(context),
              ],
            ),
            if (visual != null) ...[SizedBox(height: gap), visual],
            if (caption != null) ...[
              SizedBox(height: gap),
              Text(caption, maxLines: 1, style: captionStyle),
            ],
          ]
        : [
            _label(context),
            SizedBox(height: gap),
            _reading(context),
            if (visual != null) ...[SizedBox(height: gap), visual],
            if (caption != null) ...[
              SizedBox(height: gap),
              Text(
                caption,
                maxLines: switch (style) {
                  AppMetricTileStyle.list => 3,
                  AppMetricTileStyle.dashboard => 4,
                  _ => 2,
                },
                overflow: TextOverflow.ellipsis,
                style: captionStyle,
              ),
            ],
          ];
    final body = Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
    final radius = _radius;
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: context.shadows.elev1,
        ),
        child: Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? body : InkWell(onTap: onTap, child: body),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';

/// A card of a detail page: a caps [title] on the left, an optional
/// [trailing] text on the right, then the [children] spaced by the page's
/// gap. All copy comes from the caller.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    required this.title,
    this.trailing,
    required this.children,
    this.gap,
    this.strongTrailing = false,
  });

  final String title;
  final String? trailing;
  final List<Widget> children;

  /// Space between the children; defaults to [AppSpacing.md].
  final double? gap;

  /// Writes [trailing] as a reading (dark, bold) instead of a muted unit.
  final bool strongTrailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trailing = this.trailing;
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(color: c.textMuted),
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: AppSpacing.sm),
                Text(
                  trailing,
                  maxLines: 1,
                  style: strongTrailing
                      ? AppTypography.rowTitle.copyWith(color: c.textPrimary)
                      : AppTypography.tileUnitSmall.copyWith(
                          color: c.textMuted,
                        ),
                ),
              ],
            ],
          ),
          for (final child in children) ...[
            SizedBox(height: gap ?? AppSpacing.md),
            child,
          ],
        ],
      ),
    );
  }
}

/// A row of a legend: a dot in the [accent] colour, the [name], and the
/// [value] with an optional muted [detail] on the right.
class AppLegendRow extends StatelessWidget {
  const AppLegendRow({
    super.key,
    required this.name,
    required this.value,
    required this.accent,
    this.detail,
  });

  final String name;
  final String value;
  final String? detail;
  final AppAccent accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final detail = this.detail;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.accent(accent),
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(dimension: AppSizes.tileDot),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.rowTitle.copyWith(color: c.textPrimary),
          ),
        ),
        Text(
          value,
          maxLines: 1,
          style: AppTypography.rowTitle.copyWith(color: c.textPrimary),
        ),
        if (detail != null) ...[
          SizedBox(width: AppSpacing.sm),
          Text(
            detail,
            maxLines: 1,
            style: AppTypography.chartCaption.copyWith(color: c.textMuted),
          ),
        ],
      ],
    );
  }
}

/// Spec tiles two to a row: a muted caps label over a bold value.
class AppSpecGrid extends StatelessWidget {
  const AppSpecGrid({super.key, required this.specs});

  /// `(label, value)` pairs.
  final List<(String, String)> specs;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tile((String, String) spec) => AppCard(
      radius: AppRadius.brSpec,
      padding: EdgeInsets.all(AppSpacing.mdPlus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            spec.$1.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tileLabel.copyWith(color: c.textMuted),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            spec.$2,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.specValue.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
    return Column(
      children: [
        for (var i = 0; i < specs.length; i += 2) ...[
          if (i > 0) SizedBox(height: AppSpacing.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(specs[i])),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: i + 1 < specs.length
                      ? tile(specs[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

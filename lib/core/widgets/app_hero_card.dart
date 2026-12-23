import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Gradient card that opens a hardware page: [overline] (with an optional
/// LIVE pill when [liveLabel] is given), the big [value] with its [unit],
/// a [detail] line and an optional [trailing] widget on the right (a box
/// with a second reading, a battery...). Text is white on the [tone]
/// gradient, in both themes. All copy comes from the caller.
class AppHeroCard extends StatelessWidget {
  const AppHeroCard({
    super.key,
    required this.overline,
    required this.value,
    this.unit,
    this.detail,
    this.liveLabel,
    this.tone = AppHeroTone.blue,
    this.trailing,
    this.semanticLabel,
    this.detailStrong,
    this.large = false,
  });

  final String overline;
  final String value;
  final String? unit;
  final String? detail;

  /// Text of the LIVE pill; no pill when `null`.
  final String? liveLabel;
  final AppHeroTone tone;
  final Widget? trailing;

  /// A last line in bold white under [detail] (the time left).
  final String? detailStrong;

  /// The taller hero with the bigger number (the battery) and its padding.
  final bool large;

  /// Read instead of the texts; defaults to them.
  final String? semanticLabel;

  static const liveKey = ValueKey('app-hero-card-live');

  @override
  Widget build(BuildContext context) {
    final unit = this.unit;
    final detail = this.detail;
    final live = liveLabel;
    final trailing = this.trailing;
    final strong = detailStrong;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                overline.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.tileLabel.copyWith(
                  color: AppHeroInk.muted,
                ),
              ),
            ),
            if (live != null) ...[
              SizedBox(width: AppSpacing.sm),
              _LivePill(key: liveKey, label: live),
            ],
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style:
                    (large
                            ? AppTypography.heroValueLarge
                            : AppTypography.heroValue)
                        .copyWith(color: AppHeroInk.strong),
              ),
              if (unit != null) ...[
                SizedBox(width: AppSpacing.xxsPlus),
                Text(
                  unit,
                  style: AppTypography.heroUnit.copyWith(
                    color: AppHeroInk.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (detail != null) ...[
          SizedBox(height: AppSpacing.xs),
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.heroDetail.copyWith(color: AppHeroInk.detail),
          ),
        ],
        if (strong != null) ...[
          SizedBox(height: AppSpacing.xs),
          Text(
            strong,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.heroDetail.copyWith(
              color: AppHeroInk.strong,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: tone.gradient,
          borderRadius: AppRadius.brX3l,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSizes.heroMin),
          child: Padding(
            padding: large ? AppSpacing.heroRoomy : AppSpacing.hero,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: text),
                if (trailing != null) ...[
                  SizedBox(width: AppSpacing.md),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppHeroInk.pill,
      borderRadius: AppRadius.brFull,
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxsPlus,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppHeroInk.live,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: AppSizes.liveDot),
          ),
          SizedBox(width: AppSpacing.xsPlus - AppSizes.hairline),
          Text(
            label,
            style: AppTypography.livePill.copyWith(color: AppHeroInk.strong),
          ),
        ],
      ),
    ),
  );
}

/// A small translucent box for the right of an [AppHeroCard]: [label] over
/// a [value] ("TEMP" / "41°C").
class AppHeroStatBox extends StatelessWidget {
  const AppHeroStatBox({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppHeroInk.box,
      borderRadius: AppRadius.brLg,
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.mdPlus,
        vertical: AppSpacing.smPlus,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            style: AppTypography.livePill.copyWith(
              color: AppHeroInk.muted,
              letterSpacing: 1,
            ),
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            maxLines: 1,
            style: AppTypography.heading.copyWith(color: AppHeroInk.strong),
          ),
        ],
      ),
    ),
  );
}

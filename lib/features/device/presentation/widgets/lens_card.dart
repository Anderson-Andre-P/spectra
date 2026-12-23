import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';

/// One camera lens: a badge with its megapixels, its name and what it
/// shoots with, and a row of chips for what it can do.
class LensCard extends StatelessWidget {
  const LensCard({
    super.key,
    required this.name,
    required this.megapixels,
    required this.megapixelsUnit,
    required this.accent,
    this.detail,
    this.chips = const [],
    this.semanticLabel,
  });

  final String name;

  /// The figure on the badge (`50`); a dash when the phone does not say.
  final String megapixels;
  final String megapixelsUnit;
  final AppAccent accent;
  final String? detail;
  final List<String> chips;
  final String? semanticLabel;

  static const badgeKey = ValueKey('lens-card-badge');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final solid = c.accent(accent);
    final detail = this.detail;
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                DecoratedBox(
                  key: badgeKey,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [solid, solid.withValues(alpha: .67)],
                    ),
                    borderRadius: AppRadius.brXl,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.lensBadge,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          megapixels,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppHeroInk.strong,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          megapixelsUnit,
                          style: AppTypography.chartMicro.copyWith(
                            color: AppHeroInk.muted,
                          ),
                        ),
                      ],
                    ),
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
                      if (detail != null) ...[
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          detail,
                          style: AppTypography.chartCaption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (chips.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md),
              AppChipWrap(
                chips: [
                  for (final chip in chips)
                    AppChip(label: chip, accent: accent),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

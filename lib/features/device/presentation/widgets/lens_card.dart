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
        radius: AppRadius.brX2l,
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
                    borderRadius: AppRadius.brSpec,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.lensBadge,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            megapixels,
                            maxLines: 1,
                            style: AppTypography.lensValue.copyWith(
                              color: AppHeroInk.strong,
                            ),
                          ),
                        ),
                        Text(
                          megapixelsUnit,
                          style: AppTypography.livePill.copyWith(
                            color: AppHeroInk.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.mdPlus),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.lensName.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (detail != null) ...[
                        SizedBox(height: AppSpacing.xxsPlus),
                        Text(
                          detail,
                          style: AppTypography.lensDetail.copyWith(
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

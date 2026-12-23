import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// A row of legend entries under a chart: a dot in the accent colour and a
/// short [label], each pair [AppSpacing.lg] from the next.
class AppDotLegend extends StatelessWidget {
  const AppDotLegend({super.key, required this.entries});

  /// `(accent, label)` pairs, left to right.
  final List<(AppAccent, String)> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: AppSpacing.lgPlus - AppSpacing.xxs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (accent, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent(accent),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: AppSizes.tileDot),
              ),
              SizedBox(width: AppSpacing.xsPlus - AppSizes.hairline),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.legendText.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

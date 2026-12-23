import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Row of vertical bars, one per reading (CPU cores): each fills from the
/// bottom to its value (0 to 1, clamped) over a track, with an optional
/// label under it. A `null` value is an empty bar (core offline). The bar
/// takes its colour from [accent]. [labels], when given, has one entry per
/// bar.
class AppBarMeter extends StatelessWidget {
  const AppBarMeter({
    super.key,
    required this.values,
    this.labels,
    this.accent = AppAccent.blue,
    this.height,
    this.semanticLabel,
  });

  final List<double?> values;

  /// One entry per bar; a missing one leaves the label empty.
  final List<String>? labels;
  final AppAccent accent;
  final double? height;
  final String? semanticLabel;

  static const barKey = ValueKey('app-bar-meter-bar');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final labels = this.labels;
    final fill = c.accent(accent);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, v) in values.indexed) ...[
            if (i > 0) SizedBox(width: AppSpacing.xsPlus),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: height ?? AppSizes.barMeter,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.track,
                        borderRadius: AppRadius.brBadge,
                      ),
                      child: ClipRRect(
                        borderRadius: AppRadius.brBadge,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            key: barKey,
                            heightFactor: v?.clamp(0, 1).toDouble() ?? 0,
                            widthFactor: 1,
                            child: ColoredBox(color: fill),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (labels != null) ...[
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      i < labels.length ? labels[i] : '',
                      maxLines: 1,
                      style: AppTypography.chartMicro.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

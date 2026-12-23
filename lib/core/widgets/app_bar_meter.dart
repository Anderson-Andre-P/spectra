import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Row of slim vertical bars, one per reading (CPU cores), spread over the
/// width: each fills from the bottom to its value (0 to 1, clamped) over a
/// track. A `null` value is an empty bar (core offline, or no reading).
/// The bars take their colour from [accent], or from [accents] (one per
/// bar). Optional text columns frame each bar: [topLabels] above it (the
/// load), [labels] below it (the core's index) and [subLabels] under those
/// (its clock); each has one entry per bar.
class AppBarMeter extends StatelessWidget {
  const AppBarMeter({
    super.key,
    required this.values,
    this.labels,
    this.topLabels,
    this.subLabels,
    this.accent = AppAccent.blue,
    this.accents,
    this.height,
    this.barWidth,
    this.borderRadius,
    this.minFill = 0,
    this.gradient = false,
    this.semanticLabel,
  });

  final List<double?> values;

  /// One entry per bar; a missing one leaves the label empty.
  final List<String>? labels;
  final List<String>? topLabels;
  final List<String>? subLabels;
  final AppAccent accent;

  /// One accent per bar, instead of [accent] for all of them.
  final List<AppAccent>? accents;
  final double? height;

  /// Width of a bar; defaults to [AppSizes.barMeterWidth].
  final double? barWidth;
  final BorderRadius? borderRadius;

  /// The least a bar with a reading fills, in logical pixels: a small load
  /// still shows.
  final double minFill;

  /// Fade each bar's colour towards its end (the CPU page).
  final bool gradient;
  final String? semanticLabel;

  static const barKey = ValueKey('app-bar-meter-bar');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final labels = this.labels;
    final topLabels = this.topLabels;
    final subLabels = this.subLabels;
    final accents = this.accents;
    final trough = height ?? AppSizes.barMeter;
    final width = barWidth ?? AppSizes.barMeterWidth;
    final radius = borderRadius ?? AppRadius.brBadge;
    final textWidth = AppSizes.barMeterLabel;
    final column = topLabels != null || labels != null || subLabels != null
        ? textWidth > width
              ? textWidth
              : width
        : width;
    Widget text(List<String> from, int i, TextStyle style) => SizedBox(
      width: column,
      child: Text(
        i < from.length ? from[i] : '',
        maxLines: 1,
        textAlign: TextAlign.center,
        style: style.copyWith(color: c.textMuted),
      ),
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (i, v) in values.indexed)
            SizedBox(
              width: column,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (topLabels != null) ...[
                    Text(
                      i < topLabels.length ? topLabels[i] : '',
                      maxLines: 1,
                      style: AppTypography.coreLoad.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                  ],
                  SizedBox(
                    width: width,
                    height: trough,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.track,
                        borderRadius: radius,
                      ),
                      child: ClipRRect(
                        borderRadius: radius,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            key: barKey,
                            heightFactor: v == null
                                ? 0
                                : v
                                      .clamp(minFill / trough, 1)
                                      .clamp(0, 1)
                                      .toDouble(),
                            widthFactor: 1,
                            child: _Fill(
                              color: c.accent(
                                accents != null && i < accents.length
                                    ? accents[i]
                                    : accent,
                              ),
                              gradient: gradient,
                              radius: radius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (labels != null) ...[
                    SizedBox(height: AppSpacing.xs),
                    text(labels, i, AppTypography.coreIndex),
                  ],
                  if (subLabels != null) ...[
                    SizedBox(height: AppSpacing.xs),
                    text(subLabels, i, AppTypography.coreClock),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The filled part of a bar: flat, or fading to 73% of its colour.
class _Fill extends StatelessWidget {
  const _Fill({
    required this.color,
    required this.gradient,
    required this.radius,
  });

  final Color color;
  final bool gradient;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: gradient ? null : color,
      borderRadius: radius,
      gradient: gradient
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color.withValues(alpha: .73)],
            )
          : null,
    ),
  );
}

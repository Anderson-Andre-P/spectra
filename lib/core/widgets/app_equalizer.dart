import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Equaliser: thin rounded bars rising from a common baseline, one per
/// level (0 to 1, clamped). Used to show a live load without numbers
/// (GPU). A screen reader hears [semanticLabel] only.
class AppEqualizer extends StatelessWidget {
  const AppEqualizer({
    super.key,
    required this.levels,
    this.accent = AppAccent.indigo,
    this.height,
    this.semanticLabel,
  });

  final List<double> levels;
  final AppAccent accent;
  final double? height;
  final String? semanticLabel;

  static const barKey = ValueKey('app-equalizer-bar');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.accent(accent);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: height ?? AppSizes.equalizer,
        child: LayoutBuilder(
          builder: (context, box) {
            // In a narrow place the oldest bars give way: the newest
            // always fit.
            final bar = AppSizes.equalizerBar;
            final gap = AppSpacing.xxs;
            final fit = ((box.maxWidth + gap) / (bar + gap)).floor();
            final shown = fit >= levels.length
                ? levels
                : levels.sublist(levels.length - math.max(fit, 0));
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final level in shown)
                  SizedBox(
                    width: AppSizes.equalizerBar,
                    child: FractionallySizedBox(
                      key: barKey,
                      heightFactor: level.clamp(0.0, 1.0).toDouble(),
                      alignment: Alignment.bottomCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: AppRadius.brFull,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

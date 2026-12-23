import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// A horizontal bar filled to [value] (0 to 1, clamped) in the [accent]
/// colour on the track; a `null` value leaves the bare track. With
/// [marker] a ringed dot sits at the end of the fill (a clock between its
/// minimum and maximum). A [thick] bar is the design's core bar (10 high);
/// with [gradient] its fill fades to 67% of the accent.
class AppRangeBar extends StatelessWidget {
  const AppRangeBar({
    super.key,
    required this.value,
    this.accent = AppAccent.blue,
    this.marker = false,
    this.thick = false,
    this.gradient = false,
  });

  final double? value;
  final AppAccent accent;
  final bool marker;
  final bool thick;
  final bool gradient;

  static const fillKey = ValueKey('app-range-bar-fill');
  static const markerKey = ValueKey('app-range-bar-marker');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.accent(accent);
    final fraction = value?.clamp(0, 1).toDouble() ?? 0;
    final dot = AppSizes.gradientMarker;
    final bar = thick ? AppSizes.coreBar : AppSizes.metricBar;
    final height = marker ? dot : bar;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          clipBehavior: Clip.none,
          alignment: AlignmentDirectional.centerStart,
          children: [
            ClipRRect(
              borderRadius: AppRadius.brFull,
              child: SizedBox(
                height: bar,
                width: double.infinity,
                child: ColoredBox(
                  color: c.track,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      key: fillKey,
                      widthFactor: fraction,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: gradient ? null : color,
                          borderRadius: AppRadius.brFull,
                          gradient: gradient
                              ? LinearGradient(
                                  colors: [color, color.withValues(alpha: .67)],
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (marker && value != null)
              PositionedDirectional(
                start: (box.maxWidth - dot) * fraction,
                child: DecoratedBox(
                  key: markerKey,
                  decoration: BoxDecoration(
                    color: c.card,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color,
                      width: AppSizes.gradientMarkerBorder,
                    ),
                  ),
                  child: SizedBox.square(dimension: dot),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

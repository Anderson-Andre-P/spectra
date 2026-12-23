import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Horizontal gradient bar with a round marker at [position] (0 to 1,
/// clamped), like the temperature scale. By default the bar runs the
/// design's mint, amber, coral in both themes; [accents] replace those
/// stops from start to end (at least two). A `null`
/// [position] shows the bar without a marker. A screen reader hears
/// [semanticLabel] only.
class AppGradientScale extends StatelessWidget {
  const AppGradientScale({
    super.key,
    required this.position,
    this.accents,
    this.semanticLabel,
    this.overflow = false,
  });

  final double? position;
  final List<AppAccent>? accents;
  final String? semanticLabel;

  /// Lets the marker stand out of the bar instead of making room for it:
  /// the widget is as tall as the bar.
  final bool overflow;

  /// The default stops, and where the middle one sits (the design's 0.55).
  static const defaultColors = [
    AppScaleInk.cool,
    AppScaleInk.warm,
    AppScaleInk.hot,
  ];
  static const defaultStops = [0.0, .55, 1.0];

  static const markerKey = ValueKey('app-gradient-scale-marker');
  static const barKey = ValueKey('app-gradient-scale-bar');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final marker = AppSizes.gradientMarker;
    final accents = this.accents;
    final at = position?.clamp(0, 1).toDouble();
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: overflow ? AppSizes.gradientScale : marker,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              DecoratedBox(
                key: barKey,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.brFull,
                  gradient: accents == null
                      ? const LinearGradient(
                          colors: defaultColors,
                          stops: defaultStops,
                        )
                      : LinearGradient(
                          colors: [for (final a in accents) c.accent(a)],
                        ),
                ),
                child: SizedBox(
                  height: AppSizes.gradientScale,
                  width: double.infinity,
                ),
              ),
              if (at != null)
                Positioned(
                  top: overflow ? (AppSizes.gradientScale - marker) / 2 : null,
                  left: (box.maxWidth * at - marker / 2).clamp(
                    0.0,
                    box.maxWidth - marker,
                  ),
                  child: DecoratedBox(
                    key: markerKey,
                    decoration: BoxDecoration(
                      color: c.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.textPrimary,
                        width: AppSizes.scaleMarkerBorder,
                      ),
                    ),
                    child: SizedBox.square(dimension: marker),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

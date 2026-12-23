import 'package:material_ui/material_ui.dart';

import '../theme/app_accents.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// A read-only slider: a tinted track filled to [value] (0 to 1, clamped)
/// with the [accent]'s gradient and a white knob ringed in the accent at
/// the end of the fill (the screen's brightness). A screen reader hears
/// [semanticLabel] only.
class AppLevelSlider extends StatelessWidget {
  const AppLevelSlider({
    super.key,
    required this.value,
    this.accent = AppAccent.amber,
    this.semanticLabel,
  });

  final double value;
  final AppAccent accent;
  final String? semanticLabel;

  static const fillKey = ValueKey('app-level-slider-fill');
  static const knobKey = ValueKey('app-level-slider-knob');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fraction = value.clamp(0, 1).toDouble();
    final knob = AppSizes.sliderKnob;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: AppSizes.sliderBox,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accentTint(accent),
                  borderRadius: AppRadius.brSm,
                ),
                child: SizedBox(
                  height: AppSizes.sliderThick,
                  width: double.infinity,
                ),
              ),
              DecoratedBox(
                key: fillKey,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppSliderInk.amberFrom, AppSliderInk.amberTo],
                  ),
                  borderRadius: AppRadius.brSm,
                ),
                child: SizedBox(
                  height: AppSizes.sliderThick,
                  width: box.maxWidth * fraction,
                ),
              ),
              Positioned(
                left: box.maxWidth * fraction - knob / 2,
                child: DecoratedBox(
                  key: knobKey,
                  decoration: BoxDecoration(
                    color: AppSliderInk.knob,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: c.accent(accent),
                      width: AppSizes.sliderKnobRing,
                    ),
                  ),
                  child: SizedBox.square(dimension: knob),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

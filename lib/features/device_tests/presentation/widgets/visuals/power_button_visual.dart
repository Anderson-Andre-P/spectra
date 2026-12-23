import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Stage of the power button test: the phone from the front with an amber
/// key on its right side. While [pressed] the key sinks into the body, glows
/// and the screen takes the amber tint.
class PowerButtonVisual extends StatelessWidget {
  const PowerButtonVisual({
    super.key,
    required this.pressed,
    required this.semanticsLabel,
  });

  final bool pressed;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final amber = c.accents.amber;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: AppStageSizes.powerBodyWidth,
            height: AppStageSizes.powerBodyHeight,
            padding: EdgeInsets.all(AppStageSizes.powerBodyInset),
            decoration: BoxDecoration(
              color: c.textPrimary,
              borderRadius: BorderRadius.circular(
                AppStageSizes.powerBodyRadius,
              ),
            ),
            child: AnimatedContainer(
              duration: AppDurations.toggle,
              decoration: BoxDecoration(
                color: pressed ? amber.tint : c.track,
                borderRadius: BorderRadius.circular(
                  AppStageSizes.powerScreenRadius,
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: AppDurations.toggle,
            margin: EdgeInsets.only(
              left: pressed
                  ? AppStageSizes.powerKeyGap - AppStageSizes.powerKeyTravel
                  : AppStageSizes.powerKeyGap,
            ),
            width: AppStageSizes.powerKeyWidth,
            height: AppStageSizes.powerKeyHeight,
            decoration: BoxDecoration(
              color: amber.solid,
              borderRadius: BorderRadius.circular(AppStageSizes.powerKeyRadius),
              boxShadow: pressed
                  ? [
                      BoxShadow(
                        color: amber.solid.withValues(alpha: .6),
                        blurRadius: AppStageSizes.powerKeyGlow,
                      ),
                    ]
                  : const [],
            ),
          ),
        ],
      ),
    );
  }
}

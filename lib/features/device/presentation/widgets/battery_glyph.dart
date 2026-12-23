import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';

/// A battery drawn for a hero card: an outline in translucent white with a
/// terminal on top, filled from the bottom to [level] (0 to 100, clamped).
/// A `null` level is an empty battery.
class BatteryGlyph extends StatelessWidget {
  const BatteryGlyph({super.key, required this.level, this.semanticLabel});

  final double? level;
  final String? semanticLabel;

  static const fillKey = ValueKey('battery-glyph-fill');

  @override
  Widget build(BuildContext context) {
    final fraction = ((level ?? 0) / 100).clamp(0, 1).toDouble();
    final wall = AppSizes.batteryWall;
    final radius = BorderRadius.circular(AppSizes.batteryWidth / 3);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppHeroInk.muted,
              borderRadius: AppRadius.brSm,
            ),
            child: SizedBox(
              width: AppSizes.batteryTerminalWidth,
              height: AppSizes.batteryTerminalHeight,
            ),
          ),
          SizedBox(height: AppSpacing.xxs),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppHeroInk.pill,
              borderRadius: radius,
              border: Border.all(color: AppHeroInk.muted, width: wall),
            ),
            child: SizedBox(
              width: AppSizes.batteryWidth,
              height: AppSizes.batteryHeight,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xs),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    key: fillKey,
                    heightFactor: fraction,
                    widthFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppHeroInk.strong,
                        borderRadius: BorderRadius.circular(
                          AppSizes.batteryWidth / 4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

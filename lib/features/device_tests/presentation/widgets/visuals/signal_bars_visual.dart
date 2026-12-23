import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Stage of the SIM test: five rising emerald bars (the first [level] lit)
/// beside the [reading] ("-84 dBm") and the [detail] line ("5G NSA · Vivo").
class SignalBarsVisual extends StatelessWidget {
  const SignalBarsVisual({
    super.key,
    required this.level,
    required this.reading,
    required this.detail,
    required this.semanticsLabel,
  });

  /// Lit bars, 0 to 5.
  final int level;
  final String reading;
  final String detail;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final heights = AppStageSizes.signalBarHeights;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, h) in heights.indexed) ...[
                if (i > 0) SizedBox(width: AppStageSizes.signalBarGap),
                AnimatedContainer(
                  duration: AppDurations.gauge,
                  width: AppStageSizes.signalBarWidth,
                  height: h,
                  decoration: BoxDecoration(
                    color: i < level ? c.accents.emerald.solid : c.track,
                    borderRadius: BorderRadius.circular(
                      AppStageSizes.signalBarRadius,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(width: AppStageSizes.signalRowGap),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reading,
                style: AppStageText.signalReading.copyWith(
                  color: c.textPrimary,
                ),
              ),
              SizedBox(height: AppStageSizes.signalTextGap),
              Text(
                detail,
                style: AppStageText.signalDetail.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

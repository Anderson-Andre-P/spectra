import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Stage of the Wi-Fi test: four rising bars (the first [level] lit blue)
/// over the [reading] ("-52 dBm"). Text comes from the caller, so it is
/// already translated.
class WifiSignalVisual extends StatelessWidget {
  const WifiSignalVisual({
    super.key,
    required this.level,
    required this.reading,
    required this.semanticsLabel,
  });

  /// Lit bars, 0 to 4.
  final int level;
  final String reading;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final heights = AppStageSizes.wifiBarHeights;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, h) in heights.indexed) ...[
                if (i > 0) SizedBox(width: AppStageSizes.wifiBarGap),
                AnimatedContainer(
                  duration: AppDurations.gauge,
                  width: AppStageSizes.wifiBarWidth,
                  height: h,
                  decoration: BoxDecoration(
                    color: i < level ? c.accents.blue.solid : c.track,
                    borderRadius: BorderRadius.circular(
                      AppStageSizes.wifiBarRadius,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: AppStageSizes.wifiTextGap),
          Text(
            reading,
            style: AppStageText.wifiReading.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

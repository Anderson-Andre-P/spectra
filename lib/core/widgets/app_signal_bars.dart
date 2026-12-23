import 'package:material_ui/material_ui.dart';

import '../theme/app_accents.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Four bars of growing height, the first [level] filled in the [accent]
/// colour and the rest on the track (a Wi-Fi or mobile signal). A screen
/// reader hears [semanticLabel] only.
class AppSignalBars extends StatelessWidget {
  const AppSignalBars({
    super.key,
    required this.level,
    this.accent = AppAccent.blue,
    this.semanticLabel,
  });

  /// How many bars are lit, 0 to [bars].
  final int level;
  final AppAccent accent;
  final String? semanticLabel;

  static const bars = 4;
  static const litKey = ValueKey('app-signal-bars-lit');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lit = level.clamp(0, bars);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < bars; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.xs),
            DecoratedBox(
              key: i == lit - 1 ? litKey : null,
              decoration: BoxDecoration(
                color: i < lit ? c.accent(accent) : c.track,
                borderRadius: AppRadius.brSlimBar,
              ),
              child: SizedBox(
                width: AppSizes.signalBarWidth,
                height: AppSizes.signalBarShort + i * AppSizes.signalBarStep,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

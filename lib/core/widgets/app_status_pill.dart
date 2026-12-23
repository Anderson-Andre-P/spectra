import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_tone.dart';

/// Small rounded status label ("Normal", "Charging", "Throttled"): the
/// subtle tint of its [tone] with the tone's text, and an optional dot.
/// The text comes from the caller. Tones: success, alert, danger, info,
/// neutral (and primary).
class AppStatusPill extends StatelessWidget {
  const AppStatusPill({
    super.key,
    required this.label,
    this.tone = AppTone.neutral,
    this.dot = true,
  });

  final String label;
  final AppTone tone;
  final bool dot;

  static const dotKey = ValueKey('app-status-pill-dot');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = tone == AppTone.alert ? c.alertText : c.toneForeground(tone);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.toneBackground(tone),
        borderRadius: AppRadius.brFull,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.statusPill),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.smPlus),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dot) ...[
                DecoratedBox(
                  key: dotKey,
                  decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                  child: SizedBox.square(dimension: AppSizes.liveDot),
                ),
                SizedBox(width: AppSpacing.xsPlus),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.pill.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

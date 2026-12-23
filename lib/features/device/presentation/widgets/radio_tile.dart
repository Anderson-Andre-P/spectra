import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';

/// Half-width tile of the wireless tab: a square with the radio's [icon] in
/// the [accent] colour and the status pill ([state], in [tone]) on one line,
/// then the radio's [name] and an optional [detail].
class RadioTile extends StatelessWidget {
  const RadioTile({
    super.key,
    required this.name,
    required this.icon,
    required this.state,
    this.detail,
    this.accent = AppAccent.blue,
    this.tone = AppTone.success,
  });

  final String name;
  final IconData icon;
  final String state;
  final String? detail;
  final AppAccent accent;
  final AppTone tone;

  static const iconKey = ValueKey('radio-tile-icon');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final detail = this.detail;
    return Semantics(
      container: true,
      label: [name, state, ?detail].join(', '),
      excludeSemantics: true,
      child: AppCard(
        radius: AppRadius.brXl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The pill always shares the icon's row; a long one shrinks.
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accentTint(accent),
                    borderRadius: AppRadius.brMdPlus,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.radioIcon,
                    child: Center(
                      child: Icon(
                        icon,
                        key: iconKey,
                        size: AppSizes.radioGlyph,
                        color: c.accent(accent),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: AppStatusPill(label: state, tone: tone),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.listHeadline.copyWith(color: c.textPrimary),
            ),
            if (detail != null) ...[
              SizedBox(height: AppSpacing.sm),
              Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.chartCaption.copyWith(color: c.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

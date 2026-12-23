import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';

/// Half-width tile of the wireless tab: a square with a dot in the
/// [accent] colour and the status pill ([state], in [tone]) on one line,
/// then the radio's [name] and an optional [detail].
class RadioTile extends StatelessWidget {
  const RadioTile({
    super.key,
    required this.name,
    required this.state,
    this.detail,
    this.accent = AppAccent.blue,
    this.tone = AppTone.success,
  });

  final String name;
  final String state;
  final String? detail;
  final AppAccent accent;
  final AppTone tone;

  static const dotKey = ValueKey('radio-tile-dot');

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
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: AppSpacing.sm,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.accentTint(accent),
                      borderRadius: AppRadius.brMdPlus,
                    ),
                    child: SizedBox.square(
                      dimension: AppSizes.radioIcon,
                      child: Center(
                        child: DecoratedBox(
                          key: dotKey,
                          decoration: BoxDecoration(
                            color: c.accent(accent),
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(dimension: AppSizes.radioDot),
                        ),
                      ),
                    ),
                  ),
                  AppStatusPill(label: state, tone: tone),
                ],
              ),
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

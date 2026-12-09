import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_interactive.dart';
import 'test_result_badge.dart';

export 'test_result_badge.dart' show TestBadge;

/// A row of the tests list (component "Linha de teste"): the test's icon,
/// name, last run, result badge and a chevron. A `null` [onTap] is an
/// unavailable test: the row fades, loses the chevron and cannot be
/// opened.
class TestRow extends StatelessWidget {
  const TestRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeLabel,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final TestBadge badge;
  final String badgeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    final row = AppInteractive(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      ringInside: true,
      surface: (state) => (
        color: state.pressed ? c.sunken : c.card,
        border: null,
        shadows: const <BoxShadow>[],
      ),
      builder: (context, _) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.testRow),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                AppIconBox(
                  icon: icon,
                  size: AppSizes.settingsIcon,
                  iconSize: AppSizes.settingsGlyph,
                  borderRadius: AppRadius.brSmPlus,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.rowTitle.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                // Capped (its label ellipsizes) so large text cannot push
                // the row past the card.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * AppSizes.testBadgeMaxShare,
                  ),
                  child: TestResultBadge(badge: badge, label: badgeLabel),
                ),
                if (enabled) ...[
                  SizedBox(width: AppSpacing.md),
                  Icon(
                    Icons.chevron_right,
                    size: AppSizes.testRowChevron,
                    color: c.textMuted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: enabled,
        enabled: enabled,
        child: enabled
            ? row
            : Opacity(opacity: AppOpacity.disabledRow, child: row),
      ),
    );
  }
}

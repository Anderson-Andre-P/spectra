import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_info_rows.dart';

/// A card of a tab: a caps [title], then label / value rows (the label muted
/// on the left, the value bold on the right) with a hairline between them.
/// A row's [AppInfoRow.action] sits after its value, as in [AppInfoRows].
class KvCard extends StatelessWidget {
  const KvCard({super.key, required this.title, required this.rows});

  final String title;
  final List<AppInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tileLabel.copyWith(color: c.textMuted),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i == 0)
              SizedBox(height: AppSpacing.xs)
            else
              Divider(height: 1, thickness: 1, color: c.divider),
            _Row(rows[i]),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.row);

  final AppInfoRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final action = row.action;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 2,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.smPlus),
            child: Text(
              row.label,
              style: AppTypography.rowTitle.copyWith(
                color: c.textMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.smPlus),
                  child: Text(
                    row.value,
                    textAlign: TextAlign.end,
                    style: AppTypography.rowTitle.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              if (action != null)
                ActionLink(
                  label: action.$1,
                  semanticLabel: row.actionSemanticLabel ?? action.$1,
                  onTap: action.$2,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A text action in the link colour with a touch-target sized tap area.
class ActionLink extends StatelessWidget {
  const ActionLink({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSizes.minTouchTarget,
          minHeight: AppSizes.minTouchTarget,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.sm,
            end: AppSpacing.xs,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: AppTypography.captionBold.copyWith(
                color: context.colors.link,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

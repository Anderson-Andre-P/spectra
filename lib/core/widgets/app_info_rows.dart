import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';

/// One label / value pair of [AppInfoRows].
class AppInfoRow {
  const AppInfoRow(
    this.label,
    this.value, {
    this.action,
    this.actionSemanticLabel,
  });

  final String label;
  final String value;

  /// An optional text action under the value, e.g. "Permitir".
  final (String label, VoidCallback onTap)? action;

  /// What a screen reader says for [action], with its context.
  final String? actionSemanticLabel;
}

/// A card of label / value rows: the label muted on the left, the value in
/// bold on the right, a hairline between rows. The label of a row never
/// competes with a long value: both wrap, the value gets the larger share.
/// A row [AppInfoRow.action] sits inline after the value, in the link
/// colour; its tap area is the whole row height, so the row does not grow.
class AppInfoRows extends StatelessWidget {
  const AppInfoRows({super.key, required this.rows});

  final List<AppInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
            _row(context, rows[i]),
          ],
        ],
      ),
    );
  }

  /// A cell at least as tall as a touch target, its [child] centred in it.
  Widget _cell(Widget child, {required AlignmentGeometry alignment}) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Align(alignment: alignment, child: child),
      );

  Widget _row(BuildContext context, AppInfoRow row) {
    final c = context.colors;
    final action = row.action;
    final pad = EdgeInsets.symmetric(vertical: AppSpacing.md);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: MergeSemantics(
            child: _cell(
              alignment: AlignmentDirectional.centerStart,
              Padding(
                padding: pad,
                child: Text(
                  row.label,
                  style: AppTypography.caption.copyWith(color: c.textMuted),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: _cell(
                  alignment: AlignmentDirectional.centerEnd,
                  Padding(
                    padding: pad,
                    child: Text(
                      row.value,
                      textAlign: TextAlign.end,
                      style: AppTypography.captionBold.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              if (action != null)
                Semantics(
                  button: true,
                  label: row.actionSemanticLabel ?? action.$1,
                  onTap: action.$2,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: action.$2,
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
                            action.$1,
                            style: AppTypography.captionBold.copyWith(
                              color: c.link,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

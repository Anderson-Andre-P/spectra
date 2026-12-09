import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';

/// One label / value pair of [AppInfoRows].
class AppInfoRow {
  const AppInfoRow(this.label, this.value, {this.action});

  final String label;
  final String value;

  /// An optional text action under the value, e.g. "Permitir".
  final (String label, VoidCallback onTap)? action;
}

/// A card of label / value rows: the label muted on the left, the value in
/// bold on the right, a hairline between rows. The label of a row never
/// competes with a long value: both wrap, the value gets the larger share.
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
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            rows[i].label,
                            style: AppTypography.caption.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 3,
                          child: Text(
                            rows[i].value,
                            textAlign: TextAlign.end,
                            style: AppTypography.captionBold.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (rows[i].action case (final label, final onTap))
                    TextButton(onPressed: onTap, child: Text(label)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

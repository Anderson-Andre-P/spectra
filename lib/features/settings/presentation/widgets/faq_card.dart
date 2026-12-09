import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../application/faq_item.dart';

/// A question that opens to its answer. Announced as a button that is
/// expanded or collapsed.
class FaqCard extends StatelessWidget {
  const FaqCard({
    super.key,
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: expanded,
        child: AppCard(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ExcludeSemantics(child: AppIconBox(icon: item.icon)),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      item.question,
                      style: AppTypography.label.copyWith(color: c.textPrimary),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  ExcludeSemantics(
                    child: AnimatedRotation(
                      turns: expanded ? .5 : 0,
                      duration: AppDurations.accordion,
                      child: Icon(
                        Icons.expand_more,
                        size: AppSizes.icon,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: AppDurations.accordion,
                alignment: Alignment.topCenter,
                child: expanded
                    ? Padding(
                        padding: EdgeInsets.only(top: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(height: 1, thickness: 1, color: c.border),
                            SizedBox(height: AppSpacing.md),
                            Text(
                              item.answer,
                              style: AppTypography.body.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

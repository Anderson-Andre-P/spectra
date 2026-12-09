import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../help_strings.dart';

/// "Still have a question?": e-mail button and a LinkedIn link.
class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.strings,
    required this.onEmail,
    required this.onOpenSite,
  });

  final HelpStrings strings;
  final VoidCallback onEmail;
  final VoidCallback onOpenSite;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      child: Row(
        children: [
          const ExcludeSemantics(child: AppIconBox(icon: Icons.chat)),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.contactTitle,
                  style: AppTypography.label.copyWith(color: c.textPrimary),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  strings.contactBody,
                  style: AppTypography.caption.copyWith(color: c.textSecondary),
                ),
                Semantics(
                  link: true,
                  child: InkWell(
                    onTap: onOpenSite,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.minTouchTarget,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          strings.linkedIn,
                          style: AppTypography.captionBold.copyWith(
                            color: c.link,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          AppButton(
            label: strings.contactButton,
            onPressed: onEmail,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.md,
            expanded: false,
          ),
        ],
      ),
    );
  }
}

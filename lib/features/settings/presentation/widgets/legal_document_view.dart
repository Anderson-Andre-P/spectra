import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../legal_document.dart';

/// A scrolling legal screen: meta line, intro, summary card, numbered
/// sections, a "questions" card that opens help, and the footer.
class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({
    super.key,
    required this.document,
    required this.onBack,
    required this.onOpenHelp,
  });

  final LegalDocument document;
  final VoidCallback onBack;
  final VoidCallback onOpenHelp;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gap = SizedBox(height: AppSpacing.md);
    return Scaffold(
      appBar: AppTopBar(title: document.title, showBack: true, onBack: onBack),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.x2l,
        ),
        children: [
          Text(
            document.meta,
            style: AppTypography.caption.copyWith(color: c.textMuted),
          ),
          gap,
          Text(
            document.intro,
            style: AppTypography.body.copyWith(color: c.textPrimary),
          ),
          gap,
          _Summary(document: document),
          for (var i = 0; i < document.sections.length; i++) ...[
            gap,
            _SectionCard(index: i, section: document.sections[i]),
          ],
          gap,
          AppCard(
            onTap: onOpenHelp,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.questionsTitle,
                    style: AppTypography.label.copyWith(color: c.textPrimary),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    document.questionsLink,
                    style: AppTypography.bodySmall.copyWith(color: c.link),
                  ),
                ],
              ),
            ),
          ),
          gap,
          Center(
            child: Text(
              document.footer,
              style: AppTypography.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.primarySubtle,
        borderRadius: AppRadius.brLg,
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              document.summaryTitle.toUpperCase(),
              style: AppTypography.overline.copyWith(
                color: c.primaryForeground,
              ),
            ),
            for (final point in document.summary) ...[
              SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    point.icon,
                    size: AppSizes.iconField,
                    color: c.primaryForeground,
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          point.title,
                          style: AppTypography.label.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          point.body,
                          style: AppTypography.bodySmall.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.index, required this.section});

  final int index;
  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.primarySubtle,
                      borderRadius: AppRadius.brXs,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        '${index + 1}'.padLeft(2, '0'),
                        style: AppTypography.captionBold.copyWith(
                          color: c.primaryForeground,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      section.title,
                      style: AppTypography.section.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              section.body,
              style: AppTypography.body.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

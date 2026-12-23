import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_icon_box.dart';
import 'test_actions.dart';

/// The result state of a test (frames 53, 54). It takes the place of the
/// live area and the bottom bar: a 120 round check (passed) or error
/// (failed) mark, "{Teste} passou/falhou", a [body], the [meta] chip
/// ("Testado hoje às 14:32 · 8 de 16"), then "Repetir" and "Próximo
/// teste" (or "Concluir" on the last test).
class TestResultView extends StatelessWidget {
  const TestResultView({
    super.key,
    required this.passed,
    required this.title,
    required this.body,
    required this.meta,
    required this.repeatLabel,
    required this.onRepeat,
    required this.nextLabel,
    required this.onNext,
  });

  final bool passed;
  final String title;
  final String body;
  final String meta;
  final String repeatLabel;
  final VoidCallback onRepeat;
  final String nextLabel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.x2l),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 2 * AppSpacing.x2l).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: AppIconBox(
                        icon: passed ? Icons.check_circle : Icons.error,
                        tone: passed ? AppTone.success : AppTone.danger,
                        circle: true,
                        size: AppSizes.testResult,
                        iconSize: AppSizes.testHeroIcon,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppTypography.title.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(color: c.textMuted),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: AppRadius.brFull,
                        border: Border.all(color: c.border),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.mdPlus,
                          vertical: AppSpacing.sm,
                        ),
                        child: Text(
                          meta,
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.x2l,
          ),
          child: TestActionRow(
            buttons: [
              TestActionButton(
                label: repeatLabel,
                style: TestActionStyle.tint,
                onPressed: onRepeat,
              ),
              TestActionButton(
                label: nextLabel,
                style: TestActionStyle.primary,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

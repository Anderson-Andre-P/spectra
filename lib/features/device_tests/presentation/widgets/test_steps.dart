import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';

/// Where a checklist step stands.
enum TestStepState { done, current, pending }

/// The checklist card of the light, proximity and charging tests (frames
/// 45, 46, 48): a green check when done, a blue ring on the current step
/// and a grey ring with muted text on the steps still ahead.
class TestSteps extends StatelessWidget {
  const TestSteps({
    super.key,
    required this.steps,
    required this.doneLabel,
    required this.currentLabel,
  });

  final List<(String label, TestStepState state)> steps;

  /// What a screen reader adds after a done step ("concluído") and after
  /// the current one ("agora").
  final String doneLabel;
  final String currentLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: c.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, (label, state)) in steps.indexed) ...[
            if (i > 0) SizedBox(height: AppSpacing.mdPlus),
            Semantics(
              label: switch (state) {
                TestStepState.done => '$label, $doneLabel',
                TestStepState.current => '$label, $currentLabel',
                TestStepState.pending => label,
              },
              excludeSemantics: true,
              child: Row(
                children: [
                  _Mark(state),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.body.copyWith(
                        color: state == TestStepState.pending
                            ? c.textMuted
                            : c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.state);

  final TestStepState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: AppSizes.testStepIcon,
      height: AppSizes.testStepIcon,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == TestStepState.done ? c.successSubtle : null,
        border: switch (state) {
          TestStepState.done => null,
          TestStepState.current => Border.all(
            color: c.primary,
            width: AppSizes.testStepRing,
          ),
          TestStepState.pending => Border.all(
            color: c.border,
            width: AppSizes.testStepRing,
          ),
        },
      ),
      child: state == TestStepState.done
          ? Icon(Icons.check, size: AppSizes.testStepCheck, color: c.success)
          : null,
    );
  }
}

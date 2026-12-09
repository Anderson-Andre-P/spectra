import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../application/display_test_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';

/// The display test (frame 38): a large rounded panel in one pure colour,
/// tapped through red, green, blue, white and black, with the colour dots
/// and "Vermelho · 1 de 5" under it. The person answers "Viu algum defeito
/// na tela?" with "Falhou" or "Passou".
///
/// Reads the [TestSessionBloc] and [DisplayTestBloc] above it.
class DisplayTestPage extends StatelessWidget {
  const DisplayTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The colour panel; a tap shows the next colour.
  static const panelKey = ValueKey('display-test-panel');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.display;
    void finish(TestResult result) =>
        context.read<TestSessionBloc>().add(TestFinished(result));
    return TestScaffold(
      test: test,
      instruction: s.instruction(test),
      fillLive: true,
      live: const _ColorPanel(),
      actions: TestActions.confirm(
        question: s.question(test),
        failedLabel: s.failed,
        passedLabel: s.passed,
        onFailed: () => finish(TestResult.failed),
        onPassed: () => finish(TestResult.passed),
      ),
      onLeave: onLeave,
      onClose: onClose,
      resultBody: (run) => s.resultBody(run.test, run.result),
    );
  }
}

/// The panel, the dots and the caption, 16 apart; the panel takes the
/// height the other two leave.
class _ColorPanel extends StatelessWidget {
  const _ColorPanel();

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    const colors = AppColors.testPattern;
    final index = context.select((DisplayTestBloc b) => b.state.index);
    final caption = s.displayColorCaption(index, colors.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              label: caption,
              button: true,
              child: AppInteractive(
                key: DisplayTestPage.panelKey,
                onTap: () => context.read<DisplayTestBloc>().add(
                  const DisplayColorTapped(),
                ),
                borderRadius: AppRadius.brLgPlus,
                // The pure colour, pressed or not: a tint would hide the
                // very pixels the person is looking at.
                surface: (_) => (
                  color: colors[index],
                  border: null,
                  shadows: const <BoxShadow>[],
                ),
                builder: (_, _) => const SizedBox.expand(),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, color) in colors.indexed) ...[
                if (i > 0) SizedBox(width: AppSpacing.smPlus),
                _Dot(color: color, current: i == index),
              ],
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        ExcludeSemantics(
          child: Text(
            caption,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: c.textMuted),
          ),
        ),
      ],
    );
  }
}

/// One colour of the cycle: the shown one is larger with a ring; white
/// and black (the greys) get a thin edge.
class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.current});

  final Color color;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final grey = color.r == color.g && color.g == color.b;
    final size = current ? AppSizes.testColorDotCurrent : AppSizes.testColorDot;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: current
            ? Border.all(color: c.textPrimary, width: AppSizes.testColorDotRing)
            : grey
            ? Border.all(color: c.textMuted, width: AppSizes.testColorDotEdge)
            : null,
      ),
    );
  }
}

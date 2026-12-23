import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../application/display_test_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/device_visuals.dart';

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
      fillBody: true,
      body: const _ColorPanel(),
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

/// The stage card of the display test: the colour panel (the pure colour,
/// tapped through red, green, blue, white and black) over the colour
/// samples, with the caption as the state and the instruction below.
class _ColorPanel extends StatelessWidget {
  const _ColorPanel();

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const colors = AppColors.testPattern;
    final index = context.select((DisplayTestBloc b) => b.state.index);
    final caption = s.displayColorCaption(index, colors.length);
    return TestStageCard(
      decorative: false,
      title: caption,
      instruction: s.instruction(DeviceTest.display),
      visual: Column(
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
          SizedBox(height: AppSpacing.md),
          ExcludeSemantics(
            child: SwatchRow(colors: colors, current: index),
          ),
        ],
      ),
    );
  }
}

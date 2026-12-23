import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../application/display_test_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/device_visuals.dart';

/// The display test: a card with the colour samples, "Iniciar teste de cor"
/// under it, and the question "A tela parece certa?" with "Passou" and
/// "Falhou". The button opens a full-screen run: each tap shows the next
/// pure colour (red, green, blue, white, black, a gradient), and the tap
/// after the last returns here.
///
/// Reads the [TestSessionBloc] and [DisplayTestBloc] above it.
class DisplayTestPage extends StatelessWidget {
  const DisplayTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that opens the full-screen run.
  static const startKey = ValueKey('display-test-start');

  /// The full-screen colour, a tap shows the next one.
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
      body: const _Samples(),
      actions: TestActions.confirm(
        lead: TestActionButton(
          key: startKey,
          label: s.displayStart,
          style: TestActionStyle.primary,
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => BlocProvider.value(
                value: context.read<DisplayTestBloc>(),
                child: const _ColorRun(),
              ),
            ),
          ),
        ),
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

/// The stage card: the colour samples, the state and the instruction.
class _Samples extends StatelessWidget {
  const _Samples();

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final index = context.select((DisplayTestBloc b) => b.state.index);
    return TestStageCard(
      title: s.displayIdle,
      instruction: s.instruction(DeviceTest.display),
      visualHeight: AppTestSizes.visualDisplay,
      visual: SwatchRow(
        colors: AppColors.testPattern,
        gradient: AppTestColors.displayGradient,
        current: index,
      ),
    );
  }
}

/// The full-screen run: the pure colour of the step, over the whole screen.
class _ColorRun extends StatelessWidget {
  const _ColorRun();

  @override
  Widget build(BuildContext context) {
    const colors = AppColors.testPattern;
    final s = DeviceTestsStrings.of(context);
    final bloc = context.read<DisplayTestBloc>();
    final index = context.select((DisplayTestBloc b) => b.state.index);
    final last = bloc.colorCount - 1;
    final caption = s.displayColorCaption(index, bloc.colorCount);
    return Semantics(
      label: caption,
      button: true,
      liveRegion: true,
      child: GestureDetector(
        key: DisplayTestPage.panelKey,
        behavior: HitTestBehavior.opaque,
        onTap: () {
          bloc.add(const DisplayColorTapped());
          // The tap after the last step ends the run; the bloc wraps to the
          // first, which the samples show again.
          if (index == last) Navigator.of(context).pop();
        },
        // The pure colour: a tint would hide the very pixels in question.
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: index < colors.length ? colors[index] : null,
            gradient: index < colors.length
                ? null
                : AppTestColors.displayGradient,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

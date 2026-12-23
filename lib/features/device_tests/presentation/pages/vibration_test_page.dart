import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../application/test_session_bloc.dart';
import '../../application/vibration_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/glow_visuals.dart';

/// The vibration test: violet pulse rings, "Vibrar" and the question
/// "Sentiu o celular vibrar?".
///
/// Reads the [TestSessionBloc] and [VibrationBloc] above it.
class VibrationTestPage extends StatelessWidget {
  const VibrationTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that plays the pattern.
  static const vibrateKey = ValueKey('vibration-vibrate');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.vibration;
    final state = context.watch<VibrationBloc>().state;
    void finish(TestResult r) =>
        context.read<TestSessionBloc>().add(TestFinished(r));
    return TestScaffold(
      test: test,
      body: TestStageCard(
        visual: PulseVisual(active: state.vibrating, label: s.vibrationLength),
        visualHeight: AppTestSizes.visualPulse,
        title: state.unavailable
            ? s.unavailableDetail
            : state.vibrating
            ? s.vibrating
            : s.vibrationIdle,
        instruction: s.instruction(test),
      ),
      actions: TestActions.confirm(
        lead: TestActionButton(
          key: vibrateKey,
          label: state.played ? s.vibrateAgain : s.vibrate,
          style: TestActionStyle.primary,
          onPressed: state.vibrating || state.unavailable
              ? null
              : () =>
                    context.read<VibrationBloc>().add(const VibrateRequested()),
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

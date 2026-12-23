import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../application/power_button_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/power_button_visual.dart';

/// The power button test: the phone with an amber key, two detection cards
/// ("Tela apagada", "Tela acesa") and "Repetir" / "Falhou". It passes by
/// itself once the screen turned off and on again. The bloc listens from
/// the start and is never paused: the screen turning off pauses the app,
/// and that is what the test waits for.
///
/// Reads the [TestSessionBloc] and [PowerButtonBloc] above it.
class PowerButtonTestPage extends StatelessWidget {
  const PowerButtonTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.powerButton;
    final state = context.watch<PowerButtonBloc>().state;
    String detected(bool seen) => seen ? s.volumeDetected : s.volumeWaiting;
    final title = state.failed
        ? s.unavailableDetail
        : state.passed
        ? s.powerDone
        : state.screenOffSeen
        ? s.powerWake
        : s.powerPress;
    return AutoTestListener<PowerButtonBloc, PowerButtonState>(
      finished: (state) => state.passed,
      onRepeat: (context) =>
          context.read<PowerButtonBloc>().add(const PowerButtonReset()),
      child: TestScaffold(
        test: test,
        body: TestStageCard(
          visual: PowerButtonVisual(
            pressed: state.screenOffSeen,
            semanticsLabel: title,
          ),
          visualHeight: AppTestSizes.visualPower,
          title: title,
          instruction: s.instruction(test),
        ),
        actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestDetectRow(
              cards: [
                TestDetectCard(
                  name: s.powerScreenOff,
                  stateLabel: detected(state.screenOffSeen),
                  detected: state.screenOffSeen,
                ),
                TestDetectCard(
                  name: s.powerScreenOn,
                  stateLabel: detected(state.screenOnSeen),
                  detected: state.screenOnSeen,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            TestActions.auto(
              failedLabel: s.failed,
              repeatLabel: s.retry,
              onFailed: () => context.read<TestSessionBloc>().add(
                const TestFinished(TestResult.failed),
              ),
              onRepeat: () =>
                  context.read<PowerButtonBloc>().add(const PowerButtonReset()),
            ),
            const TestSkipButton(),
          ],
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

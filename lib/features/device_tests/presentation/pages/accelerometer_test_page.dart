import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../application/sensor_blocs.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_axes_card.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/device_visuals.dart';

/// The accelerometer test: a round level whose bubble follows gravity, a
/// card with the three axes and "Repetir" / "Falhou". It passes by itself
/// once every axis has swung enough.
///
/// Reads the [TestSessionBloc] and [AccelerometerBloc] above it.
class AccelerometerTestPage extends StatelessWidget {
  const AccelerometerTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// Earth's gravity, the bubble's and the bars' full scale (m/s²).
  static const gravity = 9.81;

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.accelerometer;
    final state = context.watch<AccelerometerBloc>().state;
    final a = state.acceleration ?? const [0.0, 0.0, 0.0];
    const names = ['X', 'Y', 'Z'];
    const accents = [AppAccent.blue, AppAccent.violet, AppAccent.emerald];
    return AutoTestListener<AccelerometerBloc, AccelerometerState>(
      finished: (state) => state.passed,
      onRepeat: (context) =>
          context.read<AccelerometerBloc>().add(const SensorTestReset()),
      child: TestScaffold(
        test: test,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestStageCard(
              visual: Semantics(
                label: s.ballSemantics(a[0], a[1]),
                child: BubbleLevelVisual(
                  // The ball rolls to the low side: against x, along y.
                  x: -a[0] / gravity,
                  y: a[1] / gravity,
                ),
              ),
              decorative: false,
              visualHeight: AppTestSizes.visualAccelerometer,
              title: state.unavailable
                  ? s.unavailableDetail
                  : state.passed
                  ? s.accelDone
                  : s.accelTilt,
              instruction: s.instruction(test),
            ),
            SizedBox(height: AppSpacing.md),
            TestAxesCard(
              title: s.axesTitle,
              axes: [
                for (var i = 0; i < 3; i++)
                  TestAxis(
                    name: names[i],
                    value: s.accelValue(a[i]),
                    share: (a[i].abs() / gravity),
                    accent: accents[i],
                  ),
              ],
            ),
          ],
        ),
        actions: TestActions.auto(
          failedLabel: s.failed,
          repeatLabel: s.retry,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onRepeat: () =>
              context.read<AccelerometerBloc>().add(const SensorTestReset()),
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/gyroscope_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_axes_card.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/gyroscope_visual.dart';

/// The gyroscope test: three rings that turn with the rotation of each axis,
/// a card with the three rates and "Passou" / "Falhou". The person judges
/// whether the rings followed the phone.
///
/// Reads the [TestSessionBloc] and [GyroscopeBloc] above it.
class GyroscopeTestPage extends StatelessWidget {
  const GyroscopeTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The rate at either end of a bar (its middle is a still axis), in rad/s.
  static const fullRate = 3.0;

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.gyroscope;
    final state = context.watch<GyroscopeBloc>().state;
    final bloc = context.read<GyroscopeBloc>();
    final r = state.reading;
    final rates = [r?.x ?? 0.0, r?.y ?? 0.0, r?.z ?? 0.0];
    const names = ['X', 'Y', 'Z'];
    const accents = [AppAccent.blue, AppAccent.violet, AppAccent.emerald];
    final title = state.failed
        ? s.unavailableDetail
        : state.passed
        ? s.gyroDone
        : s.gyroIdle;
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => bloc.add(
        visible ? const GyroscopeStarted() : const GyroscopePaused(),
      ),
      child: TestScaffold(
        test: test,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestStageCard(
              visual: GyroscopeVisual(
                rateX: rates[0],
                rateY: rates[1],
                rateZ: rates[2],
                semanticsLabel: title,
              ),
              visualHeight: AppTestSizes.visualGyroscope,
              title: title,
              instruction: s.instruction(test),
            ),
            SizedBox(height: AppSpacing.md),
            TestAxesCard(
              title: s.axesTitle,
              axes: [
                for (var i = 0; i < 3; i++)
                  TestAxis(
                    name: names[i],
                    value: s.gyroValue(rates[i]),
                    share: 0.5 + rates[i] / (2 * fullRate),
                    accent: accents[i],
                  ),
              ],
            ),
          ],
        ),
        actions: TestActions.confirm(
          question: s.question(test),
          failedLabel: s.failed,
          passedLabel: s.passed,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onPassed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.passed),
          ),
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

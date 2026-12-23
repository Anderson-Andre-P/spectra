import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../application/sensor_blocs.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/glow_visuals.dart';

/// The proximity test: a phone in green rings that light up while something
/// is near, two detection cards ("Perto", "Longe") and "Repetir" /
/// "Falhou". It passes by itself once the sensor read near and then far.
///
/// Reads the [TestSessionBloc] and [ProximityBloc] above it.
class ProximityTestPage extends StatelessWidget {
  const ProximityTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.proximity;
    final p = context.watch<ProximityBloc>().state;
    return AutoTestListener<ProximityBloc, ProximityState>(
      finished: (state) => state.passed,
      onRepeat: (context) =>
          context.read<ProximityBloc>().add(const SensorTestReset()),
      child: TestScaffold(
        test: test,
        body: TestStageCard(
          visual: ProximityVisual(near: p.near ?? false),
          visualHeight: AppTestSizes.visualProximity,
          title: p.unavailable
              ? s.unavailableDetail
              : p.passed
              ? s.proximityDone
              : p.nearSeen
              ? s.proximityMoveAway
              : s.proximityCover,
          instruction: s.instruction(test),
        ),
        actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestDetectRow(
              cards: [
                TestDetectCard(
                  name: s.proximityNear,
                  stateLabel: p.nearSeen ? s.volumeDetected : s.volumeWaiting,
                  detected: p.nearSeen,
                ),
                TestDetectCard(
                  name: s.proximityFar,
                  stateLabel: p.farSeen ? s.volumeDetected : s.volumeWaiting,
                  detected: p.farSeen,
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
                  context.read<ProximityBloc>().add(const SensorTestReset()),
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

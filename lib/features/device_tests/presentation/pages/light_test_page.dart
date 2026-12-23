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
import '../widgets/visuals/bar_visuals.dart';

/// The light sensor test: the reading over a dark-to-bright scale, two
/// detection cards ("Escuro", "Claro") and "Repetir" / "Falhou". It passes
/// by itself once the sensor was covered and then lit.
///
/// Reads the [TestSessionBloc] and [LightBloc] above it.
class LightTestPage extends StatelessWidget {
  const LightTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.lightSensor;
    final light = context.watch<LightBloc>().state;
    final lux = light.lux;
    String detected(bool seen) => seen ? s.volumeDetected : s.volumeWaiting;
    return AutoTestListener<LightBloc, LightState>(
      finished: (state) => state.passed,
      onRepeat: (context) =>
          context.read<LightBloc>().add(const SensorTestReset()),
      child: TestScaffold(
        test: test,
        body: TestStageCard(
          visual: LuxScaleVisual(
            reading: lux == null ? '—' : lux.round().toString(),
            lux: lux,
            minLabel: '0 ${s.lightUnit}',
            unitLabel: s.lightUnit,
            maxLabel: s.lightScaleMax,
          ),
          visualHeight: AppTestSizes.visualLight,
          title: light.unavailable
              ? s.unavailableDetail
              : light.passed
              ? s.lightDone
              : !light.darkSeen
              ? s.lightCover
              : light.needsMoreLight
              ? s.lightNeedMoreLight
              : s.lightUncover,
          instruction: s.instruction(test),
        ),
        actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestDetectRow(
              cards: [
                TestDetectCard(
                  name: s.lightDark,
                  stateLabel: detected(light.darkSeen),
                  detected: light.darkSeen,
                ),
                TestDetectCard(
                  name: s.lightBright,
                  stateLabel: detected(light.brightSeen),
                  detected: light.brightSeen,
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
                  context.read<LightBloc>().add(const SensorTestReset()),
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

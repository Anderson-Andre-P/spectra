import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/orientation_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/motion_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/rotation_poses_visual.dart';

/// The screen rotation test: three phone silhouettes with the one the phone
/// is held like in blue, two detection cards ("Retrato", "Paisagem") and
/// "Repetir" / "Falhou". It passes by itself once the phone was held upright
/// and on its side.
///
/// Reads the [TestSessionBloc] and [OrientationBloc] above it.
class RotationTestPage extends StatelessWidget {
  const RotationTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.rotation;
    final state = context.watch<OrientationBloc>().state;
    final bloc = context.read<OrientationBloc>();
    String detected(bool seen) => seen ? s.volumeDetected : s.volumeWaiting;
    final pose = switch (state.current) {
      ScreenOrientation.portrait => RotationPose.portrait,
      ScreenOrientation.reversePortrait => RotationPose.reversePortrait,
      ScreenOrientation.landscapeLeft ||
      ScreenOrientation.landscapeRight => RotationPose.landscape,
      ScreenOrientation.flat || null => null,
    };
    final title = state.failed
        ? s.unavailableDetail
        : state.passed
        ? s.rotationDone
        : switch (pose) {
            RotationPose.portrait => s.rotationPortrait,
            RotationPose.landscape => s.rotationLandscape,
            RotationPose.reversePortrait => s.rotationReverse,
            null => s.rotationTurn,
          };
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => bloc.add(
        visible ? const OrientationStarted() : const OrientationPaused(),
      ),
      child: AutoTestListener<OrientationBloc, OrientationState>(
        finished: (state) => state.passed,
        onRepeat: (context) =>
            context.read<OrientationBloc>().add(const OrientationReset()),
        child: TestScaffold(
          test: test,
          body: TestStageCard(
            visual: RotationPosesVisual(current: pose, semanticsLabel: title),
            visualHeight: AppTestSizes.visualRotation,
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
                    name: s.rotationPortrait,
                    stateLabel: detected(state.sawPortrait),
                    detected: state.sawPortrait,
                  ),
                  TestDetectCard(
                    name: s.rotationLandscape,
                    stateLabel: detected(state.sawLandscape),
                    detected: state.sawLandscape,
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
                onRepeat: () => bloc.add(const OrientationReset()),
              ),
              const TestSkipButton(),
            ],
          ),
          onLeave: onLeave,
          onClose: onClose,
          resultBody: (run) => s.resultBody(run.test, run.result),
        ),
      ),
    );
  }
}

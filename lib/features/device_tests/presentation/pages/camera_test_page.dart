import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../application/camera_test_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/action_outcomes.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/viewfinder_visual.dart';

/// The rear or front camera test (by the [CameraTestBloc.facing] above it):
/// a viewfinder, "Tirar foto" (the system camera app takes the picture) and
/// "Passou" / "Falhou". The person judges the photo.
///
/// Reads the [TestSessionBloc] and [CameraTestBloc] above it.
class CameraTestPage extends StatelessWidget {
  const CameraTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that opens the system camera.
  static const takeKey = ValueKey('camera-take');

  /// The zoom the viewfinder shows (the system camera app starts at 1×).
  static const zoomLabel = '1×';

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final bloc = context.read<CameraTestBloc>();
    final front = bloc.facing == CameraFacing.front;
    final test = front ? DeviceTest.frontCamera : DeviceTest.rearCamera;
    final state = context.watch<CameraTestBloc>().state;
    final title = switch (state.phase) {
      CameraTestPhase.opening => s.cameraOpening,
      CameraTestPhase.idle => front ? s.cameraFrontReady : s.cameraRearReady,
      CameraTestPhase.done => switch (state.outcome) {
        CameraOutcome.ok => s.cameraTaken,
        CameraOutcome.cancelled || null => s.cameraCancelled,
        CameraOutcome.unavailable => s.unavailableDetail,
      },
    };
    return TestScaffold(
      test: test,
      body: TestStageCard(
        visual: ViewfinderVisual(
          zoomLabel: zoomLabel,
          face: front,
          semanticsLabel: s.name(test),
        ),
        visualHeight: AppTestSizes.visualCamera,
        title: title,
        instruction: s.instruction(test),
      ),
      actions: TestActions.confirm(
        lead: TestActionButton(
          key: takeKey,
          label: state.phase == CameraTestPhase.done
              ? s.cameraAgain
              : s.cameraTake,
          style: TestActionStyle.primary,
          onPressed: state.phase == CameraTestPhase.opening
              ? null
              : () => bloc.add(const CameraOpened()),
        ),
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
    );
  }
}

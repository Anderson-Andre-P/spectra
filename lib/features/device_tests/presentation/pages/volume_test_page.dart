import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/test_session_bloc.dart';
import '../../application/volume_keys_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/device_visuals.dart';

/// The volume keys test (one screen for volume + and −): the two keys, each
/// turning green when pressed, two detection cards and "Repetir" /
/// "Falhou". Each key is saved as passed when pressed; both pass the test.
/// The keys are captured while the screen is seen, so the volume does not
/// change; coming back from the background captures them again.
///
/// Reads the [TestSessionBloc] (made for both volume tests) and
/// [VolumeKeysBloc] above it.
class VolumeTestPage extends StatelessWidget {
  const VolumeTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final keys = context.watch<VolumeKeysBloc>().state;
    String detected(bool seen) => seen ? s.volumeDetected : s.volumePressNow;
    return MultiBlocListener(
      listeners: [
        BlocListener<VolumeKeysBloc, VolumeKeysState>(
          listenWhen: (previous, current) => !previous.upSeen && current.upSeen,
          listener: (context, _) => context.read<TestSessionBloc>().add(
            const TestPartPassed(DeviceTest.volumeUp),
          ),
        ),
        BlocListener<VolumeKeysBloc, VolumeKeysState>(
          listenWhen: (previous, current) =>
              !previous.downSeen && current.downSeen,
          listener: (context, _) => context.read<TestSessionBloc>().add(
            const TestPartPassed(DeviceTest.volumeDown),
          ),
        ),
        BlocListener<VolumeKeysBloc, VolumeKeysState>(
          listenWhen: (previous, current) => !previous.passed && current.passed,
          listener: (context, _) => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.passed),
          ),
        ),
        BlocListener<TestSessionBloc, TestSessionState>(
          listenWhen: (previous, current) =>
              previous.phase == TestPhase.result &&
              current.phase == TestPhase.running,
          listener: (context, _) =>
              context.read<VolumeKeysBloc>().add(const VolumeKeysReset()),
        ),
      ],
      child: AppVisibilityListener(
        onVisibilityChanged: (visible) {
          if (visible) {
            context.read<VolumeKeysBloc>().add(const VolumeKeysListened());
          }
        },
        child: TestScaffold(
          test: DeviceTest.volumeUp,
          title: s.volumeTitle,
          body: TestStageCard(
            visual: VolumeKeysVisual(
              upDetected: keys.upSeen,
              downDetected: keys.downSeen,
              upGlyph: s.volumeUpGlyph,
              downGlyph: s.volumeDownGlyph,
            ),
            visualHeight: AppTestSizes.visualVolume,
            title: keys.unavailable ? s.unavailableDetail : s.volumePress,
            instruction:
                '${s.instruction(DeviceTest.volumeUp)} ${s.volumeNote}.',
          ),
          actions: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TestDetectRow(
                cards: [
                  TestDetectCard(
                    name: s.volumeUpLabel,
                    stateLabel: detected(keys.upSeen),
                    detected: keys.upSeen,
                  ),
                  TestDetectCard(
                    name: s.volumeDownLabel,
                    stateLabel: detected(keys.downSeen),
                    detected: keys.downSeen,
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
                    context.read<VolumeKeysBloc>().add(const VolumeKeysReset()),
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

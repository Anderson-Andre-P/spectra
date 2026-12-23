import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_permission_dialog.dart';
import '../../application/microphone_bloc.dart';
import '../../application/signal_access.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/bar_visuals.dart';

/// The microphone test: green level bars while it records 3 s, then the
/// recording plays back and the person says if they heard it. Silence
/// fails the test by itself; a missing permission is asked for with the
/// app's own dialog first.
///
/// Reads the [TestSessionBloc] and [MicrophoneBloc] above it.
class MicrophoneTestPage extends StatelessWidget {
  const MicrophoneTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that records, or asks for the permission.
  static const recordKey = ValueKey('microphone-record');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.microphone;
    return MultiBlocListener(
      listeners: [
        // Nothing was heard: the test ends as failed (and says why).
        BlocListener<MicrophoneBloc, MicrophoneState>(
          listenWhen: (previous, current) =>
              previous.phase != MicrophonePhase.silent &&
              current.phase == MicrophonePhase.silent,
          listener: (context, _) => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
        ),
        // "Repetir" on the result starts from nothing recorded.
        BlocListener<TestSessionBloc, TestSessionState>(
          listenWhen: (previous, current) =>
              previous.phase == TestPhase.result &&
              current.phase == TestPhase.running,
          listener: (context, _) =>
              context.read<MicrophoneBloc>().add(const MicrophoneReset()),
        ),
      ],
      child: _Body(onLeave: onLeave, onClose: onClose, s: s, test: test),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.onLeave,
    required this.onClose,
    required this.s,
    required this.test,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;
  final DeviceTestsStrings s;
  final DeviceTest test;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mic = context.watch<MicrophoneBloc>().state;
    final session = context.read<TestSessionBloc>();
    final denied =
        mic.access == SignalAccess.denied || mic.access == SignalAccess.blocked;
    final title = switch (mic.phase) {
      _ when denied => s.micDeniedTitle,
      MicrophonePhase.recording => s.recording(mic.seconds.clamp(0, 3)),
      MicrophonePhase.playing => s.micPlayback,
      MicrophonePhase.heard => s.micDone,
      MicrophonePhase.unavailable => s.unavailableDetail,
      MicrophonePhase.idle || MicrophonePhase.silent => s.micIdle,
    };
    final busy =
        mic.phase == MicrophonePhase.recording ||
        mic.phase == MicrophonePhase.playing;
    final failed = TestActionButton(
      label: s.failed,
      style: TestActionStyle.danger,
      onPressed: () => session.add(const TestFinished(TestResult.failed)),
    );
    final record = TestActionButton(
      key: MicrophoneTestPage.recordKey,
      label: denied ? s.micAllow : s.micRecord,
      style: TestActionStyle.primary,
      onPressed: busy || mic.phase == MicrophonePhase.unavailable
          ? null
          : () => _record(context, mic),
    );
    return TestScaffold(
      test: test,
      body: TestStageCard(
        visual: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MicLevelVisual(levels: mic.levels),
            SizedBox(height: AppSpacing.md),
            Text(
              mic.levels.isEmpty
                  ? s.micAfterNote
                  : s.micLevel(
                      (mic.levels.last * 100).round(),
                      aboveMinimum: mic.peak >= MicrophoneBloc.minLevel,
                    ),
              style: AppTestText.visualLabel.copyWith(color: c.textMuted),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        visualHeight: AppTestSizes.visualMic,
        title: title,
        instruction: s.instruction(test),
      ),
      actions: mic.phase == MicrophonePhase.heard
          ? TestActions.confirm(
              lead: record,
              question: s.question(test),
              failedLabel: s.failed,
              passedLabel: s.passed,
              onFailed: () =>
                  session.add(const TestFinished(TestResult.failed)),
              onPassed: () =>
                  session.add(const TestFinished(TestResult.passed)),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                record,
                SizedBox(height: AppSpacing.md),
                TestActionRow(
                  buttons: [
                    TestActionButton(
                      label: s.retry,
                      style: TestActionStyle.tint,
                      onPressed: () => context.read<MicrophoneBloc>().add(
                        const MicrophoneReset(),
                      ),
                    ),
                    failed,
                  ],
                ),
              ],
            ),
      onLeave: onLeave,
      onClose: onClose,
      resultBody: (run) => s.resultBody(run.test, run.result),
    );
  }

  Future<void> _record(BuildContext context, MicrophoneState mic) async {
    final bloc = context.read<MicrophoneBloc>();
    switch (mic.access) {
      case SignalAccess.blocked:
        bloc.add(const MicrophoneSettingsRequested());
      case SignalAccess.denied:
        final allowed = await showAppPermissionDialog(
          context,
          icon: Icons.mic,
          title: s.micPermissionTitle,
          body: s.micPermissionBody,
          allowLabel: s.micPermissionAllow,
          notNowLabel: s.micPermissionNotNow,
        );
        if (allowed ?? false) bloc.add(const MicrophoneAllowed());
      case SignalAccess.checking ||
          SignalAccess.granted ||
          SignalAccess.unavailable:
        bloc.add(const MicrophoneRecordRequested());
    }
  }
}

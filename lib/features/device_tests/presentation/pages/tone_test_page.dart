import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../application/test_session_bloc.dart';
import '../../application/tone_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/bar_visuals.dart';

/// The loudspeaker and call-speaker tests: a sound wave, "Tocar tom" /
/// "Parar" and the question "Ouviu o som…?". While headphones are connected
/// the tone would leave through them, so the title asks to remove them and
/// the button waits.
///
/// Reads the [TestSessionBloc] and the [ToneBloc] above it; [test] is
/// [DeviceTest.loudspeaker] or [DeviceTest.earpiece].
class ToneTestPage extends StatelessWidget {
  const ToneTestPage({
    super.key,
    required this.test,
    required this.onLeave,
    required this.onClose,
  }) : assert(
         test == DeviceTest.loudspeaker || test == DeviceTest.earpiece,
         'the tone plays on the loudspeaker or the earpiece',
       );

  /// The button that starts and stops the tone.
  static const playKey = ValueKey('tone-play');

  final DeviceTest test;
  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final tone = context.watch<ToneBloc>().state;
    final earpiece = test == DeviceTest.earpiece;
    void finish(TestResult r) =>
        context.read<TestSessionBloc>().add(TestFinished(r));
    return TestScaffold(
      test: test,
      body: TestStageCard(
        visual: SoundWaveVisual(playing: tone.playing),
        visualHeight: AppTestSizes.visualWave,
        title: tone.headphones
            ? s.headphonesNotice
            : tone.unavailable
            ? s.unavailableDetail
            : tone.playing
            ? (earpiece ? s.earpiecePlaying : s.tonePlaying)
            : s.toneIdle,
        instruction: earpiece
            ? '${s.instruction(test)} ${s.earpieceNote}.'
            : s.instruction(test),
      ),
      actions: TestActions.confirm(
        lead: TestActionButton(
          key: playKey,
          label: tone.playing ? s.toneStop : s.tonePlay,
          style: TestActionStyle.primary,
          onPressed: tone.headphones || tone.unavailable
              ? null
              : () => context.read<ToneBloc>().add(const TonePressed()),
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

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../application/haptics_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/action_outcomes.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/haptic_pills_visual.dart';

/// The haptics test: one pill per effect (tapping one plays it), "Tocar
/// efeito" to play the chosen one again and "Passou" / "Falhou". The person
/// judges whether the effects feel different.
///
/// Reads the [TestSessionBloc] and [HapticsBloc] above it.
class HapticsTestPage extends StatelessWidget {
  const HapticsTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that plays the chosen effect again.
  static const playKey = ValueKey('haptics-play');

  /// The effect "Tocar efeito" plays before one was chosen.
  static const firstEffect = HapticEffect.medium;

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.haptics;
    final state = context.watch<HapticsBloc>().state;
    final bloc = context.read<HapticsBloc>();
    const effects = HapticEffect.values;
    final last = state.last;
    return TestScaffold(
      test: test,
      body: TestStageCard(
        // The pills wrap from the start edge of the whole card width.
        visual: SizedBox(
          width: double.infinity,
          child: HapticPillsVisual(
            labels: [for (final e in effects) s.hapticLabel(e)],
            selected: last == null ? null : effects.indexOf(last),
            onSelected: (i) => bloc.add(HapticPlayed(effects[i])),
          ),
        ),
        decorative: false,
        visualHeight: AppTestSizes.visualHaptics,
        title: state.failed
            ? s.hapticsFailed
            : last == null
            ? s.hapticsIdle
            : s.hapticsPlayed(last),
        instruction: s.instruction(test),
      ),
      actions: TestActions.confirm(
        lead: TestActionButton(
          key: playKey,
          label: s.hapticsPlay,
          style: TestActionStyle.primary,
          onPressed: () => bloc.add(HapticPlayed(last ?? firstEffect)),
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

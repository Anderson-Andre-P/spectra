import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../application/test_session_bloc.dart';
import '../../application/torch_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/glow_visuals.dart';

/// The flashlight test: an amber glow that lights with the LED, "Ligar" /
/// "Desligar", and the question "A lanterna do celular acendeu?" answered
/// with "Passou" or "Falhou".
///
/// Reads the [TestSessionBloc] and [TorchBloc] above it.
class FlashlightTestPage extends StatelessWidget {
  const FlashlightTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that switches the LED.
  static const toggleKey = ValueKey('flashlight-toggle');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.flashlight;
    final torch = context.watch<TorchBloc>().state;
    void finish(TestResult r) =>
        context.read<TestSessionBloc>().add(TestFinished(r));
    return TestScaffold(
      test: test,
      body: TestStageCard(
        visual: TorchVisual(on: torch.on),
        visualHeight: AppTestSizes.visualTorch,
        title: torch.unavailable
            ? s.unavailableDetail
            : torch.on
            ? s.torchOn
            : s.torchOff,
        instruction: s.instruction(test),
      ),
      actions: TestActions.confirm(
        lead: TestActionButton(
          key: toggleKey,
          label: torch.on ? s.torchTurnOff : s.torchTurnOn,
          style: TestActionStyle.primary,
          onPressed: torch.unavailable
              ? null
              : () => context.read<TorchBloc>().add(const TorchToggled()),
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

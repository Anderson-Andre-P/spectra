import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../application/fingerprint_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/hardware_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/glow_visuals.dart';

/// The fingerprint test: indigo rings closing on a dot, "Ler digital" (the
/// system prompt) and "Repetir" / "Falhou". It passes by itself when the
/// prompt recognizes a finger.
///
/// Reads the [TestSessionBloc] and [FingerprintBloc] above it.
class FingerprintTestPage extends StatelessWidget {
  const FingerprintTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that shows the system prompt.
  static const scanKey = ValueKey('fingerprint-scan');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.fingerprint;
    final phase = context.watch<FingerprintBloc>().state.phase;
    void scan() => context.read<FingerprintBloc>().add(
      FingerprintScanRequested(
        BiometricPromptText(
          title: s.fingerprintPromptTitle,
          subtitle: s.fingerprintPromptSubtitle,
          cancel: s.fingerprintPromptCancel,
        ),
      ),
    );
    return AutoTestListener<FingerprintBloc, FingerprintState>(
      finished: (state) => state.phase == FingerprintPhase.recognized,
      onRepeat: (context) =>
          context.read<FingerprintBloc>().add(const FingerprintReset()),
      child: TestScaffold(
        test: test,
        body: TestStageCard(
          visual: FingerprintVisual(
            state: switch (phase) {
              FingerprintPhase.recognized => FingerprintVisualState.recognized,
              FingerprintPhase.rejected => FingerprintVisualState.rejected,
              _ => FingerprintVisualState.idle,
            },
          ),
          visualHeight: AppTestSizes.visualFingerprint,
          title: switch (phase) {
            FingerprintPhase.idle => s.fingerprintIdle,
            FingerprintPhase.scanning => s.fingerprintScanning,
            FingerprintPhase.recognized => s.fingerprintRecognized,
            FingerprintPhase.rejected => s.fingerprintRejected,
            FingerprintPhase.noneEnrolled => s.fingerprintNoneEnrolled,
            FingerprintPhase.unavailable => s.fingerprintUnavailable,
          },
          instruction: s.instruction(test),
        ),
        actions: TestActions.auto(
          lead: TestActionButton(
            key: scanKey,
            label:
                phase == FingerprintPhase.rejected ||
                    phase == FingerprintPhase.unavailable
                ? s.fingerprintRetry
                : s.fingerprintScan,
            style: TestActionStyle.primary,
            onPressed:
                phase == FingerprintPhase.scanning ||
                    phase == FingerprintPhase.noneEnrolled
                ? null
                : scan,
          ),
          failedLabel: s.failed,
          repeatLabel: s.retry,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onRepeat: scan,
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

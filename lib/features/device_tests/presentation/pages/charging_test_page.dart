import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../application/charging_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_chips.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/device_visuals.dart';

/// The charging test: a plug beside a battery, two detection cards ("Cabo
/// conectado", "Cabo removido"), chips with the charger's readings and
/// "Repetir" / "Falhou". It passes by itself once a charger was plugged in
/// and taken out.
///
/// Reads the [TestSessionBloc] and [ChargingBloc] above it.
class ChargingTestPage extends StatelessWidget {
  const ChargingTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.charging;
    final charging = context.watch<ChargingBloc>().state;
    final reading = charging.reading;
    final plugged = reading?.plugged ?? false;
    final level = reading?.levelPercent;
    final amps = reading?.currentUa;
    final volts = reading?.voltageMv;
    String detected(bool seen) => seen ? s.volumeDetected : s.volumeWaiting;
    return AutoTestListener<ChargingBloc, ChargingState>(
      finished: (state) => state.passed,
      onRepeat: (context) =>
          context.read<ChargingBloc>().add(const ChargingReset()),
      child: TestScaffold(
        test: test,
        body: TestStageCard(
          visual: ChargeVisual(
            level: level == null ? null : level / 100,
            plugged: plugged,
          ),
          visualHeight: AppTestSizes.visualCharging,
          title: charging.unavailable
              ? s.unavailableDetail
              : charging.passed
              ? s.chargingDone
              : !charging.connectedSeen
              ? s.chargingPlug
              : s.chargingUnplug,
          instruction: s.instruction(test),
        ),
        actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestDetectRow(
              cards: [
                TestDetectCard(
                  name: s.chargerConnected,
                  stateLabel: detected(charging.connectedSeen),
                  detected: charging.connectedSeen,
                ),
                TestDetectCard(
                  name: s.chargerRemoved,
                  stateLabel: detected(charging.removedSeen),
                  detected: charging.removedSeen,
                ),
              ],
            ),
            if (reading != null) ...[
              SizedBox(height: AppSpacing.md),
              TestChips(
                labels: [
                  plugged ? s.chargingNow : s.notCharging,
                  if (plugged && amps != null && volts != null && level != null)
                    s.chargingValues(amps.abs() / 1e6, volts / 1000, level),
                ],
              ),
            ],
            SizedBox(height: AppSpacing.md),
            TestActions.auto(
              failedLabel: s.failed,
              repeatLabel: s.retry,
              onFailed: () => context.read<TestSessionBloc>().add(
                const TestFinished(TestResult.failed),
              ),
              onRepeat: () =>
                  context.read<ChargingBloc>().add(const ChargingReset()),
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

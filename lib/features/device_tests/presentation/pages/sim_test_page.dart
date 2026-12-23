import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/signal_access.dart';
import '../../application/sim_signal_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/signal_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_signal_widgets.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/signal_bars_visual.dart';

/// The SIM signal test: five signal bars beside the dBm and the network
/// type and carrier of the SIM with a signal, a card with every SIM and
/// "Passou" / "Falhou". The phone permission is asked with the app's own
/// dialog first.
///
/// Reads the [TestSessionBloc] and [SimSignalBloc] above it.
class SimTestPage extends StatelessWidget {
  const SimTestPage({super.key, required this.onLeave, required this.onClose});

  /// The button that asks for the permission (only while it is missing).
  static const allowKey = ValueKey('sim-allow');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  /// Lit bars (0 to 5) for a signal of [dbm].
  static int levelOf(int? dbm) => switch (dbm) {
    null => 0,
    >= -70 => 5,
    >= -85 => 4,
    >= -95 => 3,
    >= -105 => 2,
    >= -115 => 1,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.sim;
    final state = context.watch<SimSignalBloc>().state;
    final bloc = context.read<SimSignalBloc>();
    final sims = state.sims ?? const <SimSignal>[];
    SimSignal? lead;
    for (final sim in sims) {
      if (sim.dbm != null) {
        lead = sim;
        break;
      }
    }
    lead ??= sims.isEmpty ? null : sims.first;
    final needsPermission = signalNeedsPermission(state.access);
    void ask(SignalAccess access) => askSignalPermission(
      context,
      access: access,
      kind: SignalPermissionKind.phone,
      onAllowed: () => bloc.add(const SimSignalPermissionAllowed()),
      onSettings: () => bloc.add(const SimSignalSettingsRequested()),
    );
    final dbm = lead?.dbm;
    final detail = [?lead?.technology, ?lead?.carrier].join(' · ');
    final title = switch (state.access) {
      SignalAccess.denied || SignalAccess.blocked => s.permissionNeededTitle,
      SignalAccess.unavailable => s.unavailableDetail,
      SignalAccess.checking => s.simWaiting,
      SignalAccess.granted =>
        state.failed && sims.isEmpty
            ? s.simFailed
            : state.sims == null
            ? s.simWaiting
            : sims.isEmpty
            ? s.simNone
            : dbm == null
            ? s.simNoSignal
            : [?lead?.technology, s.dbm(dbm)].join(' · '),
    };
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => bloc.add(
        visible ? const SimSignalStarted() : const SimSignalPaused(),
      ),
      child: BlocListener<SimSignalBloc, SimSignalState>(
        listenWhen: (previous, current) =>
            previous.access != SignalAccess.denied &&
            current.access == SignalAccess.denied,
        listener: (context, state) => ask(state.access),
        child: TestScaffold(
          test: test,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TestStageCard(
                // Large text shrinks the row instead of overflowing the card.
                visual: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SignalBarsVisual(
                    level: levelOf(dbm),
                    reading: dbm == null ? '—' : s.dbm(dbm),
                    detail: detail,
                    semanticsLabel: title,
                  ),
                ),
                visualHeight: AppTestSizes.visualSim,
                title: title,
                instruction: state.access == SignalAccess.blocked
                    ? s.permissionBlockedBody
                    : s.instruction(test),
              ),
              if (sims.isNotEmpty) ...[
                SizedBox(height: AppSpacing.md),
                TestKeyValueCard(
                  title: s.simCards,
                  rows: [
                    for (final sim in sims)
                      (
                        s.simSlot(sim.slot + 1),
                        [
                          ?sim.carrier,
                          if (sim.esim ?? false) s.simEsim,
                          if (sim.carrier == null && sim.dbm != null)
                            s.dbm(sim.dbm!),
                        ].join(' · ').ifEmpty('—'),
                      ),
                    if (sims.any((sim) => sim.roaming != null))
                      (
                        s.simRoaming,
                        sims.any((sim) => sim.roaming ?? false)
                            ? s.simOn
                            : s.simOff,
                      ),
                  ],
                ),
              ],
            ],
          ),
          actions: TestActions.confirm(
            lead: needsPermission
                ? signalPermissionButton(
                    context,
                    key: allowKey,
                    access: state.access,
                    kind: SignalPermissionKind.phone,
                    onAllowed: () =>
                        bloc.add(const SimSignalPermissionAllowed()),
                    onSettings: () =>
                        bloc.add(const SimSignalSettingsRequested()),
                  )
                : null,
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
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

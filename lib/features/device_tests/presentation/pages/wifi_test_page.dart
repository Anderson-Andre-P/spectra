import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/signal_access.dart';
import '../../application/test_session_bloc.dart';
import '../../application/wifi_scan_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/signal_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_signal_widgets.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/wifi_signal_visual.dart';

/// The Wi-Fi test: four signal bars over the dBm of the connected (or the
/// strongest) network, the networks the scan saw, "Escanear de novo" and
/// "Passou" / "Falhou". The location permission is asked with the app's own
/// dialog first; the person judges the result.
///
/// Reads the [TestSessionBloc] and [WifiScanBloc] above it.
class WifiTestPage extends StatelessWidget {
  const WifiTestPage({super.key, required this.onLeave, required this.onClose});

  /// The button that scans again, or asks for the permission.
  static const scanKey = ValueKey('wifi-scan');

  /// Rows listed under the stage card.
  static const maxRows = 6;

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  /// Lit bars (0 to 4) for a signal of [dbm].
  static int levelOf(int? dbm) => switch (dbm) {
    null => 0,
    >= -50 => 4,
    >= -60 => 3,
    >= -70 => 2,
    >= -80 => 1,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.wifi;
    final state = context.watch<WifiScanBloc>().state;
    final bloc = context.read<WifiScanBloc>();
    final networks = state.networks ?? const <WifiNetwork>[];
    WifiNetwork? connected;
    for (final n in networks) {
      if (n.connected) connected = n;
    }
    final lead = connected ?? (networks.isEmpty ? null : networks.first);
    final needsPermission = signalNeedsPermission(state.access);
    void ask(SignalAccess access) => askSignalPermission(
      context,
      access: access,
      kind: SignalPermissionKind.location,
      onAllowed: () => bloc.add(const WifiScanPermissionAllowed()),
      onSettings: () => bloc.add(const WifiScanSettingsRequested()),
    );
    final title = switch (state.access) {
      SignalAccess.denied || SignalAccess.blocked => s.permissionNeededTitle,
      SignalAccess.unavailable => s.unavailableDetail,
      SignalAccess.checking => s.wifiScanning,
      SignalAccess.granted =>
        state.scanning && state.networks == null
            ? s.wifiScanning
            : state.failed && networks.isEmpty
            ? s.wifiFailed
            : networks.isEmpty
            ? s.wifiNone
            : connected != null
            ? s.wifiConnectedTo(connected.ssid ?? s.wifiHidden)
            : s.wifiFound(networks.length),
    };
    final dbm = lead?.rssiDbm;
    final reading = dbm == null ? '—' : s.dbm(dbm);
    return AppVisibilityListener(
      onVisibilityChanged: (visible) {
        if (visible) bloc.add(const WifiScanStarted());
      },
      child: BlocListener<WifiScanBloc, WifiScanState>(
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
                visual: WifiSignalVisual(
                  level: levelOf(dbm),
                  reading: reading,
                  semanticsLabel: '${s.name(test)} $reading',
                ),
                visualHeight: AppTestSizes.visualWifi,
                title: title,
                instruction:
                    needsPermission && state.access == SignalAccess.blocked
                    ? s.permissionBlockedBody
                    : s.instruction(test),
              ),
              if (networks.isNotEmpty) ...[
                SizedBox(height: AppSpacing.md),
                TestResultsCard(
                  title: s.wifiResults,
                  items: [
                    for (final n in networks.take(maxRows))
                      TestResultItem(
                        name: n.ssid ?? s.wifiHidden,
                        detail: [
                          if (n.bandGhz != null) s.ghz(n.bandGhz!),
                          if (n.secured != null)
                            n.secured! ? s.wifiSecured : s.wifiOpenNetwork,
                          if (n.rssiDbm != null) s.dbm(n.rssiDbm!),
                        ].join(' · '),
                        pill: n.connected ? s.wifiConnected : s.wifiSeen,
                        tone: n.connected ? AppTone.success : AppTone.neutral,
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
                    key: scanKey,
                    access: state.access,
                    kind: SignalPermissionKind.location,
                    onAllowed: () =>
                        bloc.add(const WifiScanPermissionAllowed()),
                    onSettings: () =>
                        bloc.add(const WifiScanSettingsRequested()),
                  )
                : TestActionButton(
                    key: scanKey,
                    label: s.wifiScanAgain,
                    style: TestActionStyle.primary,
                    onPressed:
                        state.scanning || state.access != SignalAccess.granted
                        ? null
                        : () => bloc.add(const WifiScanRepeated()),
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
        ),
      ),
    );
  }
}

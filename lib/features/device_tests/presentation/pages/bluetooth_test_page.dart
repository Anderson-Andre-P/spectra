import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/bluetooth_bloc.dart';
import '../../application/bluetooth_scan_bloc.dart';
import '../../application/signal_access.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/signal_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_signal_widgets.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/radar_visual.dart';

/// The Bluetooth test: a blue radar with one blip per device the scan saw,
/// the list of those devices, "Escanear de novo" and "Passou" / "Falhou".
/// While the adapter is off the main button opens the system settings
/// ("Ativar"); once it is on the scan starts, after the app's own dialog
/// for the nearby-devices permission.
///
/// The phone reports how strong each device is, not where it is: the
/// blip's distance from the centre follows the signal, its angle is only
/// spread so the blips do not overlap.
///
/// Reads the [TestSessionBloc], [BluetoothBloc] and [BluetoothScanBloc]
/// above it.
class BluetoothTestPage extends StatelessWidget {
  const BluetoothTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that opens the Bluetooth settings.
  static const enableKey = ValueKey('bluetooth-enable');

  /// The button that scans again, or asks for the permission.
  static const scanKey = ValueKey('bluetooth-scan');

  /// Rows listed under the stage card.
  static const maxRows = 6;

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  /// Where a device is drawn on the radar: the stronger its signal, the
  /// nearer the centre; the angle comes from its address.
  static List<RadarDot> dotsOf(List<NearbyBluetoothDevice> devices) => [
    for (final d in devices)
      RadarDot(
        angle: (d.address.codeUnits.fold<int>(0, (a, b) => a * 31 + b) % 360)
            .toDouble(),
        // −40 dBm is as near as the radar draws, −100 dBm the edge.
        radius: (((-(d.rssiDbm ?? -100)) - 40) / 60).clamp(0.15, 1.0),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.bluetooth;
    final bt = context.watch<BluetoothBloc>().state;
    final scan = context.watch<BluetoothScanBloc>().state;
    final scanBloc = context.read<BluetoothScanBloc>();
    final off = bt.on == false;
    final devices = scan.devices;
    final needsPermission = !off && signalNeedsPermission(scan.access);
    void ask(SignalAccess access) => askSignalPermission(
      context,
      access: access,
      kind: SignalPermissionKind.nearbyDevices,
      onAllowed: () => scanBloc.add(const BluetoothScanPermissionAllowed()),
      onSettings: () => scanBloc.add(const BluetoothScanSettingsRequested()),
    );
    final title = bt.unavailable
        ? s.unavailableDetail
        : off
        ? s.bluetoothOff
        : switch (scan.access) {
            SignalAccess.denied ||
            SignalAccess.blocked => s.permissionNeededTitle,
            SignalAccess.unavailable => s.unavailableDetail,
            SignalAccess.checking => s.bluetoothScanning,
            SignalAccess.granted =>
              scan.failed && devices.isEmpty
                  ? s.bluetoothFailed
                  : scan.scanning
                  ? devices.isEmpty
                        ? s.bluetoothScanning
                        : s.bluetoothScanningCount(devices.length)
                  : devices.isEmpty
                  ? s.bluetoothNone
                  : s.bluetoothFound(devices.length),
          };
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => scanBloc.add(
        visible ? const BluetoothScanStarted() : const BluetoothScanPaused(),
      ),
      child: MultiBlocListener(
        listeners: [
          // The adapter turned on (from the settings) after a scan that
          // could not start: scan now.
          BlocListener<BluetoothBloc, BluetoothState>(
            listenWhen: (previous, current) =>
                previous.on != true && current.on == true,
            listener: (context, state) {
              if (scanBloc.state.failed) {
                scanBloc.add(const BluetoothScanStarted());
              }
            },
          ),
          BlocListener<BluetoothScanBloc, BluetoothScanState>(
            listenWhen: (previous, current) =>
                previous.access != SignalAccess.denied &&
                current.access == SignalAccess.denied,
            listener: (context, state) => ask(state.access),
          ),
        ],
        child: TestScaffold(
          test: test,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TestStageCard(
                visual: RadarVisual(
                  dots: dotsOf(devices),
                  accent: AppAccent.blue,
                  semanticsLabel: title,
                ),
                visualHeight: AppTestSizes.visualBluetooth,
                title: title,
                instruction: off
                    ? s.bluetoothOffBody
                    : scan.access == SignalAccess.blocked
                    ? s.permissionBlockedBody
                    : s.instruction(test),
              ),
              if (devices.isNotEmpty) ...[
                SizedBox(height: AppSpacing.md),
                TestResultsCard(
                  title: s.bluetoothResults,
                  items: [
                    for (final d in devices.take(maxRows))
                      TestResultItem(
                        name: d.name ?? d.address,
                        detail: [
                          s.bluetoothKind(d.kind),
                          if (d.rssiDbm != null) s.dbm(d.rssiDbm!),
                        ].join(' · '),
                        pill: s.bluetoothNearby,
                        tone: AppTone.primary,
                      ),
                  ],
                ),
              ],
            ],
          ),
          actions: TestActions.confirm(
            lead: off
                ? TestActionButton(
                    key: enableKey,
                    label: s.bluetoothEnable,
                    style: TestActionStyle.primary,
                    onPressed: () => context.read<BluetoothBloc>().add(
                      const BluetoothSettingsRequested(),
                    ),
                  )
                : needsPermission
                ? signalPermissionButton(
                    context,
                    key: scanKey,
                    access: scan.access,
                    kind: SignalPermissionKind.nearbyDevices,
                    onAllowed: () =>
                        scanBloc.add(const BluetoothScanPermissionAllowed()),
                    onSettings: () =>
                        scanBloc.add(const BluetoothScanSettingsRequested()),
                  )
                : TestActionButton(
                    key: scanKey,
                    label: s.bluetoothScanAgain,
                    style: TestActionStyle.primary,
                    onPressed:
                        scan.scanning || scan.access != SignalAccess.granted
                        ? null
                        : () => scanBloc.add(const BluetoothScanRepeated()),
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

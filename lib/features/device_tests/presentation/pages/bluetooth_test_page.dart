import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../application/bluetooth_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_listeners.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/radar_visual.dart';

/// The Bluetooth test: a blue radar, the adapter's state as the title and
/// "Ativar" (the system settings) while it is off. It passes by itself once
/// the adapter is on; the phone's list of nearby devices is not read, so
/// none is drawn.
///
/// Reads the [TestSessionBloc] and [BluetoothBloc] above it.
class BluetoothTestPage extends StatelessWidget {
  const BluetoothTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The button that opens the Bluetooth settings.
  static const enableKey = ValueKey('bluetooth-enable');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.bluetooth;
    final bt = context.watch<BluetoothBloc>().state;
    final off = bt.on == false;
    return AutoTestListener<BluetoothBloc, BluetoothState>(
      finished: (state) => state.on == true,
      // Reading again is all "Repetir" has to do here.
      onRepeat: (context) =>
          context.read<BluetoothBloc>().add(const BluetoothStarted()),
      child: TestScaffold(
        test: test,
        body: TestStageCard(
          visual: RadarVisual(
            dots: const [],
            accent: AppAccent.blue,
            semanticsLabel: bt.on == true ? s.bluetoothOn : s.bluetoothOff,
          ),
          visualHeight: AppTestSizes.visualBluetooth,
          title: bt.unavailable
              ? s.unavailableDetail
              : bt.on == true
              ? s.bluetoothOn
              : s.bluetoothOff,
          instruction: off ? s.bluetoothOffBody : s.instruction(test),
        ),
        actions: TestActions.auto(
          lead: off
              ? TestActionButton(
                  key: enableKey,
                  label: s.bluetoothEnable,
                  style: TestActionStyle.primary,
                  onPressed: () => context.read<BluetoothBloc>().add(
                    const BluetoothSettingsRequested(),
                  ),
                )
              : null,
          failedLabel: s.failed,
          repeatLabel: s.retry,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onRepeat: () =>
              context.read<BluetoothBloc>().add(const BluetoothStarted()),
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/bluetooth_scan_bloc.dart';
import 'package:spectra/features/device_tests/application/signal_access.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_signals.dart';

import 'signal_fakes.dart';

const _buds = NearbyBluetoothDevice(
  address: '••:••:••:DD:EE:FF',
  name: 'Buds',
  rssiDbm: -46,
  kind: BluetoothKind.audio,
);

void main() {
  late FakeSignals repo;
  setUp(() => repo = FakeSignals());

  BluetoothScanBloc build() => BluetoothScanBloc(
    gateOf(repo, TestPermission.nearbyDevices),
    WatchBluetoothScan(repo),
  );

  blocTest<BluetoothScanBloc, BluetoothScanState>(
    'scans when granted, lists the devices and stops when the stream closes',
    build: build,
    act: (b) async {
      b.add(const BluetoothScanStarted());
      await Future<void>.delayed(Duration.zero);
      repo.bluetoothController.add(const [_buds]);
      await Future<void>.delayed(Duration.zero);
      await repo.bluetoothController.close();
    },
    expect: () => [
      const BluetoothScanState(access: SignalAccess.granted, scanning: true),
      const BluetoothScanState(
        access: SignalAccess.granted,
        scanning: true,
        devices: [_buds],
      ),
      const BluetoothScanState(access: SignalAccess.granted, devices: [_buds]),
    ],
  );

  blocTest<BluetoothScanBloc, BluetoothScanState>(
    'a denied permission waits for the dialog, then asks and scans',
    build: build,
    setUp: () {
      repo
        ..current = TestAccess.denied
        ..afterRequest = TestAccess.granted;
    },
    act: (b) async {
      b.add(const BluetoothScanStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const BluetoothScanPermissionAllowed());
    },
    expect: () => [
      const BluetoothScanState(access: SignalAccess.denied),
      const BluetoothScanState(access: SignalAccess.granted, scanning: true),
    ],
  );

  blocTest<BluetoothScanBloc, BluetoothScanState>(
    'a permanent refusal is blocked and settings open',
    build: build,
    setUp: () => repo.current = TestAccess.blocked,
    act: (b) async {
      b.add(const BluetoothScanStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const BluetoothScanSettingsRequested());
    },
    expect: () => [const BluetoothScanState(access: SignalAccess.blocked)],
    verify: (_) => expect(repo.settingsOpened, 1),
  );

  blocTest<BluetoothScanBloc, BluetoothScanState>(
    'a stream error says the scan failed and keeps what was seen',
    build: build,
    act: (b) async {
      b.add(const BluetoothScanStarted());
      await Future<void>.delayed(Duration.zero);
      repo.bluetoothController.add(const [_buds]);
      await Future<void>.delayed(Duration.zero);
      repo.bluetoothController.addError(unavailable);
    },
    skip: 2,
    expect: () => [
      const BluetoothScanState(
        access: SignalAccess.granted,
        devices: [_buds],
        failed: true,
      ),
    ],
  );

  blocTest<BluetoothScanBloc, BluetoothScanState>(
    'scanning again forgets the list and scans once more',
    build: build,
    act: (b) async {
      b.add(const BluetoothScanStarted());
      await Future<void>.delayed(Duration.zero);
      repo.bluetoothController.add(const [_buds]);
      await Future<void>.delayed(Duration.zero);
      b.add(const BluetoothScanRepeated());
    },
    skip: 2,
    expect: () => [
      const BluetoothScanState(access: SignalAccess.granted, scanning: true),
    ],
    verify: (_) => expect(repo.bluetoothScans, 2),
  );

  blocTest<BluetoothScanBloc, BluetoothScanState>(
    'scanning again without the permission does nothing',
    build: build,
    act: (b) => b.add(const BluetoothScanRepeated()),
    expect: () => <BluetoothScanState>[],
  );
}

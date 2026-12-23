import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/signal_access.dart';
import 'package:spectra/features/device_tests/application/wifi_scan_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/usecases/scan_wifi.dart';

import 'signal_fakes.dart';

const _home = WifiNetwork(ssid: 'home', rssiDbm: -40, connected: true);

void main() {
  late FakeSignals repo;
  setUp(() => repo = FakeSignals()..networks = [_home]);

  WifiScanBloc build() =>
      WifiScanBloc(gateOf(repo, TestPermission.location), ScanWifi(repo));

  blocTest<WifiScanBloc, WifiScanState>(
    'scans when the permission is granted',
    build: build,
    act: (b) => b.add(const WifiScanStarted()),
    expect: () => [
      const WifiScanState(access: SignalAccess.granted, scanning: true),
      const WifiScanState(access: SignalAccess.granted, networks: [_home]),
    ],
    verify: (b) => expect(b.state.passed, isTrue),
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'asks for the dialog when the permission is denied',
    setUp: () => repo.current = TestAccess.denied,
    build: build,
    act: (b) => b.add(const WifiScanStarted()),
    expect: () => [const WifiScanState(access: SignalAccess.denied)],
    verify: (_) => expect(repo.scans, 0),
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'scans after the person allows',
    setUp: () => repo.current = TestAccess.denied,
    build: build,
    act: (b) => b.add(const WifiScanPermissionAllowed()),
    expect: () => [
      const WifiScanState(access: SignalAccess.granted, scanning: true),
      const WifiScanState(access: SignalAccess.granted, networks: [_home]),
    ],
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'a refusal in the system prompt stays denied, a permanent one blocks',
    setUp: () {
      repo
        ..current = TestAccess.denied
        ..afterRequest = TestAccess.blocked;
    },
    build: build,
    act: (b) => b.add(const WifiScanPermissionAllowed()),
    expect: () => [const WifiScanState(access: SignalAccess.blocked)],
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'a blocked permission opens the settings',
    build: build,
    act: (b) => b.add(const WifiScanSettingsRequested()),
    expect: () => <WifiScanState>[],
    verify: (_) => expect(repo.settingsOpened, 1),
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'an unreadable permission is unavailable',
    setUp: () => repo.accessError = unavailable,
    build: build,
    act: (b) => b.add(const WifiScanStarted()),
    expect: () => [const WifiScanState(access: SignalAccess.unavailable)],
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'a failed scan keeps the last networks and says failed',
    build: build,
    seed: () =>
        const WifiScanState(access: SignalAccess.granted, networks: [_home]),
    setUp: () => repo.scanError = unavailable,
    act: (b) => b.add(const WifiScanRepeated()),
    expect: () => [
      const WifiScanState(
        access: SignalAccess.granted,
        scanning: true,
        networks: [_home],
      ),
      const WifiScanState(
        access: SignalAccess.granted,
        networks: [_home],
        failed: true,
      ),
    ],
  );

  blocTest<WifiScanBloc, WifiScanState>(
    'repeating before the permission is granted does nothing',
    build: build,
    act: (b) => b.add(const WifiScanRepeated()),
    expect: () => <WifiScanState>[],
    verify: (_) => expect(repo.scans, 0),
  );

  test('an empty scan does not pass', () {
    expect(
      const WifiScanState(access: SignalAccess.granted, networks: []).passed,
      isFalse,
    );
  });
}

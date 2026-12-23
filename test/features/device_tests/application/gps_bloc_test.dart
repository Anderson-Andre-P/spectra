import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/gps_bloc.dart';
import 'package:spectra/features/device_tests/application/signal_access.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_signals.dart';

import 'signal_fakes.dart';

const _searching = GpsReading(satellitesVisible: 8, satellitesUsed: 0);
const _fixed = GpsReading(
  latitude: -23.5,
  longitude: -46.6,
  accuracyM: 5,
  satellitesVisible: 18,
  satellitesUsed: 9,
);

void main() {
  late FakeSignals repo;
  setUp(() => repo = FakeSignals());

  GpsBloc build() =>
      GpsBloc(gateOf(repo, TestPermission.location), WatchGps(repo));

  blocTest<GpsBloc, GpsState>(
    'searches, then has a fix',
    build: build,
    act: (b) async {
      b.add(const GpsStarted());
      await Future<void>.delayed(Duration.zero);
      repo.gpsController.add(_searching);
      await Future<void>.delayed(Duration.zero);
      repo.gpsController.add(_fixed);
    },
    expect: () => [
      const GpsState(access: SignalAccess.granted),
      const GpsState(access: SignalAccess.granted, reading: _searching),
      const GpsState(access: SignalAccess.granted, reading: _fixed),
    ],
    verify: (b) {
      expect(b.state.passed, isTrue);
      expect(b.state.searching, isFalse);
    },
  );

  test('searching until the first fix', () {
    expect(
      const GpsState(
        access: SignalAccess.granted,
        reading: _searching,
      ).searching,
      isTrue,
    );
    expect(const GpsState(access: SignalAccess.denied).searching, isFalse);
  });

  blocTest<GpsBloc, GpsState>(
    'denied waits for the dialog, then listens',
    setUp: () => repo.current = TestAccess.denied,
    build: build,
    act: (b) async {
      b.add(const GpsStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const GpsPermissionAllowed());
      await Future<void>.delayed(Duration.zero);
      repo.gpsController.add(_fixed);
    },
    expect: () => [
      const GpsState(access: SignalAccess.denied),
      const GpsState(access: SignalAccess.granted),
      const GpsState(access: SignalAccess.granted, reading: _fixed),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'a stream error says failed and keeps the last reading',
    build: build,
    act: (b) async {
      b.add(const GpsStarted());
      await Future<void>.delayed(Duration.zero);
      repo.gpsController.add(_searching);
      await Future<void>.delayed(Duration.zero);
      repo.gpsController.addError(unavailable);
    },
    skip: 2,
    expect: () => [
      const GpsState(
        access: SignalAccess.granted,
        reading: _searching,
        failed: true,
      ),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'pausing stops listening',
    build: build,
    act: (b) async {
      b.add(const GpsStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const GpsPaused());
      await Future<void>.delayed(Duration.zero);
      repo.gpsController.add(_fixed);
    },
    expect: () => [const GpsState(access: SignalAccess.granted)],
  );

  blocTest<GpsBloc, GpsState>(
    'a blocked permission opens the settings',
    setUp: () => repo.current = TestAccess.blocked,
    build: build,
    act: (b) async {
      b.add(const GpsStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const GpsSettingsRequested());
    },
    expect: () => [const GpsState(access: SignalAccess.blocked)],
    verify: (_) => expect(repo.settingsOpened, 1),
  );
}

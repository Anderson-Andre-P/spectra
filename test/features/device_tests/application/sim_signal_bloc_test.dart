import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/signal_access.dart';
import 'package:spectra/features/device_tests/application/sim_signal_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_signals.dart';

import 'signal_fakes.dart';

const _sim = SimSignal(slot: 0, carrier: 'Vivo', technology: '5G', dbm: -92);

void main() {
  late FakeSignals repo;
  setUp(() => repo = FakeSignals());

  SimSignalBloc build() =>
      SimSignalBloc(gateOf(repo, TestPermission.phone), WatchSimSignals(repo));

  blocTest<SimSignalBloc, SimSignalState>(
    'shows each SIM as it reports',
    build: build,
    act: (b) async {
      b.add(const SimSignalStarted());
      await Future<void>.delayed(Duration.zero);
      repo.simController.add([_sim]);
    },
    expect: () => [
      const SimSignalState(access: SignalAccess.granted),
      const SimSignalState(access: SignalAccess.granted, sims: [_sim]),
    ],
    verify: (b) => expect(b.state.passed, isTrue),
  );

  test('a SIM without a dBm does not pass; no SIM does not pass', () {
    expect(const SimSignalState(sims: [SimSignal(slot: 0)]).passed, isFalse);
    expect(const SimSignalState(sims: []).passed, isFalse);
  });

  blocTest<SimSignalBloc, SimSignalState>(
    'asks the dialog first when denied',
    setUp: () => repo.current = TestAccess.denied,
    build: build,
    act: (b) => b.add(const SimSignalStarted()),
    expect: () => [const SimSignalState(access: SignalAccess.denied)],
  );

  blocTest<SimSignalBloc, SimSignalState>(
    'listens after the person allows',
    setUp: () => repo.current = TestAccess.denied,
    build: build,
    act: (b) async {
      b.add(const SimSignalPermissionAllowed());
      await Future<void>.delayed(Duration.zero);
      repo.simController.add([_sim]);
    },
    expect: () => [
      const SimSignalState(access: SignalAccess.granted),
      const SimSignalState(access: SignalAccess.granted, sims: [_sim]),
    ],
  );

  blocTest<SimSignalBloc, SimSignalState>(
    'a stream error says failed',
    build: build,
    act: (b) async {
      b.add(const SimSignalStarted());
      await Future<void>.delayed(Duration.zero);
      repo.simController.addError(unavailable);
    },
    skip: 1,
    expect: () => [
      const SimSignalState(access: SignalAccess.granted, failed: true),
    ],
  );

  blocTest<SimSignalBloc, SimSignalState>(
    'settings and pause',
    build: build,
    act: (b) async {
      b.add(const SimSignalSettingsRequested());
      b.add(const SimSignalPaused());
    },
    expect: () => <SimSignalState>[],
    verify: (_) => expect(repo.settingsOpened, 1),
  );
}

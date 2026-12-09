import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/settings/application/background_history_bloc.dart';
import 'package:spectra/features/settings/domain/repositories/background_history_repository.dart';
import 'package:spectra/features/settings/domain/usecases/read_background_history.dart';
import 'package:spectra/features/settings/domain/usecases/set_background_history.dart';

class _Repo implements BackgroundHistoryRepository {
  bool enabled = false;
  Object? readError;
  Object? setError;

  /// When set, `setEnabled` saves the flag and then fails (the service did
  /// not start).
  bool saveThenFail = false;
  final saved = <bool>[];

  @override
  Future<bool> isEnabled() async {
    final e = readError;
    if (e != null) throw e;
    return enabled;
  }

  @override
  Future<void> setEnabled(bool value) async {
    final e = setError;
    if (e != null) throw e;
    saved.add(value);
    enabled = value;
    if (saveThenFail) throw const UnavailableException('start failed');
  }
}

void main() {
  late _Repo repo;
  BackgroundHistoryBloc build() => BackgroundHistoryBloc(
    read: ReadBackgroundHistory(repo),
    set: SetBackgroundHistory(repo),
  );

  setUp(() => repo = _Repo());

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'refresh shows what the platform says',
    build: build,
    setUp: () => repo.enabled = true,
    act: (b) => b.add(const BackgroundHistoryRefreshed()),
    expect: () => [const BackgroundHistoryState(enabled: true)],
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'a refresh after "Parar" turned it off natively shows off',
    build: build,
    seed: () => const BackgroundHistoryState(enabled: true),
    act: (b) => b.add(const BackgroundHistoryRefreshed()),
    expect: () => [const BackgroundHistoryState()],
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'a failed read shows off',
    build: build,
    seed: () => const BackgroundHistoryState(enabled: true),
    setUp: () => repo.readError = const UnavailableException('x'),
    act: (b) => b.add(const BackgroundHistoryRefreshed()),
    expect: () => [const BackgroundHistoryState()],
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'turning on shows on and saves it',
    build: build,
    act: (b) => b.add(const BackgroundHistoryToggled(true)),
    expect: () => [const BackgroundHistoryState(enabled: true)],
    verify: (_) => expect(repo.saved, [true]),
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'turning off saves it',
    build: build,
    seed: () => const BackgroundHistoryState(enabled: true),
    act: (b) => b.add(const BackgroundHistoryToggled(false)),
    expect: () => [const BackgroundHistoryState()],
    verify: (_) => expect(repo.saved, [false]),
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'a refused change shows what the platform holds',
    build: build,
    setUp: () => repo.setError = const UnavailableException('x'),
    act: (b) => b.add(const BackgroundHistoryToggled(true)),
    expect: () => [
      const BackgroundHistoryState(enabled: true),
      const BackgroundHistoryState(),
    ],
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'a half-done change (saved, service failed) keeps the switch on',
    build: build,
    setUp: () => repo.saveThenFail = true,
    act: (b) => b.add(const BackgroundHistoryToggled(true)),
    expect: () => [const BackgroundHistoryState(enabled: true)],
    verify: (b) => expect(b.state.enabled, repo.enabled),
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'quick double flips run in order and end on the last one',
    build: build,
    act: (b) => b
      ..add(const BackgroundHistoryToggled(true))
      ..add(const BackgroundHistoryToggled(false)),
    expect: () => [
      const BackgroundHistoryState(enabled: true),
      const BackgroundHistoryState(),
    ],
    verify: (_) => expect(repo.saved, [true, false]),
  );

  blocTest<BackgroundHistoryBloc, BackgroundHistoryState>(
    'a refresh queued behind a flip waits for it',
    build: build,
    act: (b) => b
      ..add(const BackgroundHistoryToggled(true))
      ..add(const BackgroundHistoryRefreshed()),
    expect: () => [const BackgroundHistoryState(enabled: true)],
  );
}

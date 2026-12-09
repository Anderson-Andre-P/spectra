import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/settings/domain/repositories/background_history_repository.dart';
import 'package:spectra/features/settings/domain/usecases/read_background_history.dart';
import 'package:spectra/features/settings/domain/usecases/set_background_history.dart';

class _Repo implements BackgroundHistoryRepository {
  _Repo({this.enabled = false, this.error});

  bool enabled;
  final Object? error;
  final saved = <bool>[];

  @override
  Future<bool> isEnabled() async {
    final e = error;
    if (e != null) throw e;
    return enabled;
  }

  @override
  Future<void> setEnabled(bool value) async {
    final e = error;
    if (e != null) throw e;
    saved.add(value);
  }
}

void main() {
  test('read returns the stored flag', () async {
    final r = await ReadBackgroundHistory(_Repo(enabled: true))(
      const NoParams(),
    );
    expect(r, const Success(true));
  });

  test('read maps a failure and never throws', () async {
    final r = await ReadBackgroundHistory(
      _Repo(error: const UnavailableException('x')),
    )(const NoParams());
    expect(
      r,
      isA<ResultFailure<bool>>().having(
        (f) => f.failure,
        'failure',
        isA<UnavailableFailure>(),
      ),
    );
  });

  test('set saves the choice and returns it', () async {
    final repo = _Repo();
    final r = await SetBackgroundHistory(repo)(true);
    expect(r, const Success(true));
    expect(repo.saved, [true]);
  });

  test('set maps a failure and never throws', () async {
    final r = await SetBackgroundHistory(
      _Repo(error: const UnavailableException('x')),
    )(false);
    expect(r, isA<ResultFailure<bool>>());
  });
}

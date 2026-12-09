import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/settings/domain/entities/app_info.dart';
import 'package:spectra/features/settings/domain/repositories/app_info_repository.dart';
import 'package:spectra/features/settings/domain/usecases/read_app_info.dart';

class _Repo implements AppInfoRepository {
  _Repo(this.error);

  final Object? error;

  @override
  Future<AppInfo> read() async {
    final e = error;
    if (e != null) throw e;
    return const AppInfo(version: '1.0.0', build: '1');
  }
}

void main() {
  test('returns the info on success', () async {
    final r = await ReadAppInfo(_Repo(null))(const NoParams());
    expect(
      r,
      isA<Success<AppInfo>>().having(
        (s) => s.value,
        'value',
        const AppInfo(version: '1.0.0', build: '1'),
      ),
    );
  });

  test('maps an unavailable source to UnavailableFailure', () async {
    final r = await ReadAppInfo(_Repo(const UnavailableException('none')))(
      const NoParams(),
    );
    expect(
      r,
      isA<ResultFailure<AppInfo>>().having(
        (f) => f.failure,
        'failure',
        const UnavailableFailure(),
      ),
    );
  });

  test('maps anything else to UnexpectedFailure', () async {
    final r = await ReadAppInfo(_Repo(StateError('x')))(const NoParams());
    expect(
      r,
      isA<ResultFailure<AppInfo>>().having(
        (f) => f.failure,
        'failure',
        const UnexpectedFailure(),
      ),
    );
  });
}

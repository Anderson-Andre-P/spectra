import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/settings/application/about_bloc.dart';
import 'package:spectra/features/settings/domain/entities/app_info.dart';
import 'package:spectra/features/settings/domain/repositories/app_info_repository.dart';
import 'package:spectra/features/settings/domain/usecases/read_app_info.dart';

class _Repo implements AppInfoRepository {
  _Repo({this.fail = false});

  final bool fail;

  @override
  Future<AppInfo> read() async {
    if (fail) throw const UnavailableException('none');
    return const AppInfo(version: '1.0.0', build: '1');
  }
}

void main() {
  blocTest<AboutBloc, AboutState>(
    'emits the info once read',
    build: () => AboutBloc(ReadAppInfo(_Repo())),
    act: (b) => b.add(const AboutStarted()),
    expect: () => [
      const AboutState(
        info: AppInfo(version: '1.0.0', build: '1'),
        loading: false,
      ),
    ],
  );

  blocTest<AboutBloc, AboutState>(
    'emits an empty info when unavailable',
    build: () => AboutBloc(ReadAppInfo(_Repo(fail: true))),
    act: (b) => b.add(const AboutStarted()),
    expect: () => [const AboutState(info: AppInfo(), loading: false)],
  );
}

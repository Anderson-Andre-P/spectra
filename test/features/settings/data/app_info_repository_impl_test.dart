import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/features/settings/data/app_info_repository_impl.dart';
import 'package:spectra/features/settings/domain/entities/app_info.dart';

class _Channel implements DeviceChannel {
  _Channel(this.data);

  final Map<String, Object?>? data;
  String? asked;

  @override
  Future<Map<String, Object?>> read(String section) async {
    asked = section;
    final d = data;
    if (d == null) throw const UnavailableException('no app section');
    return d;
  }

  @override
  Stream<Map<String, Object?>> sensors() => const Stream.empty();

  @override
  Future<void> openLocationSettings() async {}

  @override
  Future<List<Map<String, Object?>>> history(DateTime since) async => const [];

  @override
  Future<void> startHistory() async {}

  @override
  Future<void> stopHistory() async {}

  @override
  Future<bool> historyEnabled() async => false;

  @override
  Future<void> setHistoryEnabled(bool on) async {}
}

void main() {
  test('reads the app section and parses version and build', () async {
    final channel = _Channel({'versionName': '1.0.0', 'versionCode': 1});
    final info = await AppInfoRepositoryImpl(channel).read();
    expect(channel.asked, 'app');
    expect(info, const AppInfo(version: '1.0.0', build: '1'));
  });

  test('a missing or wrongly typed value is null', () {
    expect(appInfoFromMap(const {}), const AppInfo());
    expect(
      appInfoFromMap(const {'versionName': 3, 'versionCode': 'x'}),
      const AppInfo(),
    );
    expect(appInfoFromMap(const {'versionName': ''}), const AppInfo());
  });

  test('an unavailable channel is rethrown for the usecase to map', () {
    expect(
      AppInfoRepositoryImpl(_Channel(null)).read(),
      throwsA(isA<UnavailableException>()),
    );
  });
}

import '../../../core/platform/device_channel.dart';
import '../domain/entities/app_info.dart';
import '../domain/repositories/app_info_repository.dart';

/// [AppInfoRepository] over the `app` section of the native [DeviceChannel].
final class AppInfoRepositoryImpl implements AppInfoRepository {
  const AppInfoRepositoryImpl(this._channel);

  final DeviceChannel _channel;

  @override
  Future<AppInfo> read() async => appInfoFromMap(await _channel.read('app'));
}

/// Parses the `app` section; a wrong or missing type is an absent value.
AppInfo appInfoFromMap(Map<String, Object?> map) => AppInfo(
  version: switch (map['versionName']) {
    final String s when s.isNotEmpty => s,
    _ => null,
  },
  build: switch (map['versionCode']) {
    final num n => '${n.toInt()}',
    _ => null,
  },
);

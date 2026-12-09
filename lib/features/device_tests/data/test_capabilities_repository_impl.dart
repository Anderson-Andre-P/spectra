import '../../../core/error/app_exception.dart';
import '../../../core/platform/device_channel.dart';
import '../domain/entities/test_capabilities.dart';
import '../domain/repositories/test_capabilities_repository.dart';
import 'models/test_capabilities_model.dart';

/// Reads the `tests` section once per app run and keeps it. When the platform
/// has no source (iOS), only the Flutter-only tests are available.
final class TestCapabilitiesRepositoryImpl
    implements TestCapabilitiesRepository {
  TestCapabilitiesRepositoryImpl(this._channel);

  final DeviceChannel _channel;
  Future<TestCapabilities>? _kept;

  @override
  Future<TestCapabilities> read() => _kept ??= _load();

  Future<TestCapabilities> _load() async {
    try {
      return testCapabilitiesFromMap(await _channel.read('tests'));
    } on UnavailableException {
      return const TestCapabilities.flutterOnly();
    }
  }
}

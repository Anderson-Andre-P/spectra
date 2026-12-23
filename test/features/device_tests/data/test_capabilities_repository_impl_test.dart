import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/features/device_tests/data/models/test_capabilities_model.dart';
import 'package:spectra/features/device_tests/data/test_capabilities_repository_impl.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';

class _Channel implements DeviceChannel {
  _Channel(this.map);

  final Map<String, Object?>? map;
  var reads = 0;

  @override
  Future<Map<String, Object?>> read(String section) async {
    reads++;
    expect(section, 'tests');
    final m = map;
    if (m == null) throw const UnavailableException('no native side');
    return m;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a false key makes its tests unavailable; null leaves them', () {
    final c = testCapabilitiesFromMap({
      'flashlight': false,
      'multitouchPoints': 1,
      'volumeButtons': null,
      'bluetooth': true,
      'battery': false,
    });

    expect(c.unavailable, {DeviceTest.flashlight, DeviceTest.charging});
    expect(c.maxTouchPoints, 1);
    expect(c.isAvailable(DeviceTest.multitouch), isFalse);
    expect(c.isAvailable(DeviceTest.volumeUp), isTrue);
    expect(c.isAvailable(DeviceTest.bluetooth), isTrue);
  });

  test('volumeButtons false removes both volume tests', () {
    final c = testCapabilitiesFromMap({'volumeButtons': false});

    expect(c.unavailable, {DeviceTest.volumeUp, DeviceTest.volumeDown});
  });

  test('the sensor, radio, camera and haptics keys decide their tests', () {
    final c = testCapabilitiesFromMap({
      'accelerometer': false,
      'compass': false,
      'gyroscope': false,
      'wifi': false,
      'gps': false,
      'sim': false,
      'rearCamera': false,
      'frontCamera': false,
      'haptics': false,
      'powerButton': null,
    });

    expect(c.unavailable, {
      DeviceTest.accelerometer,
      DeviceTest.rotation,
      DeviceTest.compass,
      DeviceTest.gyroscope,
      DeviceTest.wifi,
      DeviceTest.gps,
      DeviceTest.sim,
      DeviceTest.rearCamera,
      DeviceTest.frontCamera,
      DeviceTest.haptics,
    });
    expect(c.isAvailable(DeviceTest.powerButton), isTrue);
  });

  test('an empty map leaves every test available', () {
    final c = testCapabilitiesFromMap({});

    expect(c.available, DeviceTest.values);
    expect(c.maxTouchPoints, isNull);
  });

  test('a channel failure reads as flutterOnly', () async {
    final repo = TestCapabilitiesRepositoryImpl(_Channel(null));

    expect(await repo.read(), const TestCapabilities.flutterOnly());
  });

  test('reads once and keeps the result', () async {
    final channel = _Channel({'flashlight': false});
    final repo = TestCapabilitiesRepositoryImpl(channel);

    final a = await repo.read();
    final b = await repo.read();

    expect(a, b);
    expect(channel.reads, 1);
  });
}

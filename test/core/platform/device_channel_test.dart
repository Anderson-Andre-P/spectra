import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/device_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const method = MethodChannel('app.spectra/device');
  const channel = PlatformDeviceChannel();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(method, null));

  test('reads a section as a map', () async {
    messenger.setMockMethodCallHandler(method, (call) async {
      expect(call.method, 'read');
      expect(call.arguments, {'section': 'cpu'});
      return {'chipset': 'Tensor G3'};
    });
    expect(await channel.read('cpu'), {'chipset': 'Tensor G3'});
  });

  test('a null reply is an empty map', () async {
    messenger.setMockMethodCallHandler(method, (_) async => null);
    expect(await channel.read('cpu'), isEmpty);
  });

  test('a missing native side is unavailable', () async {
    messenger.setMockMethodCallHandler(method, null);
    expect(channel.read('cpu'), throwsA(isA<UnavailableException>()));
  });

  test('a platform error is unavailable', () async {
    messenger.setMockMethodCallHandler(
      method,
      (_) async => throw PlatformException(code: 'unknown_section'),
    );
    expect(channel.read('nope'), throwsA(isA<UnavailableException>()));
  });

  test('opens the location settings through the channel', () async {
    String? called;
    messenger.setMockMethodCallHandler(method, (call) async {
      called = call.method;
      return true;
    });
    await channel.openLocationSettings();
    expect(called, 'openLocationSettings');
  });

  test('opening the location settings without a native side is a no-op', () {
    messenger.setMockMethodCallHandler(method, null);
    expect(channel.openLocationSettings(), completes);
  });
}

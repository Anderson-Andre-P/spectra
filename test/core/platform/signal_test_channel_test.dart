import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/signal_test_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const signals = MethodChannel('app.spectra/signals');
  const tests = MethodChannel('app.spectra/tests');
  const gps = EventChannel('app.spectra/gps');
  const sim = EventChannel('app.spectra/sim');
  const power = EventChannel('app.spectra/power');
  const channel = PlatformSignalTestChannel();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(signals, null);
    messenger.setMockMethodCallHandler(tests, null);
    messenger.setMockStreamHandler(gps, null);
    messenger.setMockStreamHandler(sim, null);
    messenger.setMockStreamHandler(power, null);
  });

  test('wifiScan returns the networks', () async {
    messenger.setMockMethodCallHandler(signals, (call) async {
      expect(call.method, 'wifiScan');
      return [
        {'ssid': 'home', 'rssi': -50},
      ];
    });
    expect(await channel.wifiScan(), [
      {'ssid': 'home', 'rssi': -50},
    ]);
  });

  test('captureImage sends the facing and returns the outcome', () async {
    MethodCall? seen;
    messenger.setMockMethodCallHandler(signals, (call) async {
      seen = call;
      return 'ok';
    });
    expect(await channel.captureImage(front: true), 'ok');
    expect(seen?.method, 'captureImage');
    expect(seen?.arguments, {'facing': 'front'});
    await channel.captureImage(front: false);
    expect(seen?.arguments, {'facing': 'rear'});
  });

  test('haptic goes to the tests channel', () async {
    MethodCall? seen;
    messenger.setMockMethodCallHandler(tests, (call) async {
      seen = call;
      return null;
    });
    await channel.haptic('strong');
    expect(seen?.method, 'haptic');
    expect(seen?.arguments, {'effect': 'strong'});
  });

  test('a missing native side or a native error is unavailable', () async {
    await expectLater(channel.wifiScan(), throwsA(isA<UnavailableException>()));
    messenger.setMockMethodCallHandler(signals, (call) async {
      throw PlatformException(code: 'unavailable', message: 'Wi-Fi is off');
    });
    await expectLater(
      channel.captureImage(front: false),
      throwsA(
        isA<UnavailableException>().having(
          (e) => e.message,
          'message',
          'Wi-Fi is off',
        ),
      ),
    );
  });

  test('the streams emit and cancelling reaches native', () async {
    var cancelled = 0;
    void listen(EventChannel c, Object event) {
      messenger.setMockStreamHandler(
        c,
        MockStreamHandler.inline(
          onListen: (_, sink) => sink.success(event),
          onCancel: (_) => cancelled++,
        ),
      );
    }

    listen(gps, {'latitude': 1.0});
    listen(sim, [
      {'slot': 0},
    ]);
    listen(power, 'screenOff');
    final seen = <Object>[];
    final subs = [
      channel.gps().listen(seen.add),
      channel.sim().listen(seen.add),
      channel.power().listen(seen.add),
    ];
    await Future<void>.delayed(Duration.zero);
    expect(seen, [
      {'latitude': 1.0},
      [
        {'slot': 0},
      ],
      'screenOff',
    ]);
    for (final s in subs) {
      await s.cancel();
    }
    expect(cancelled, 3);
  });

  test('a native stream error is unavailable', () async {
    messenger.setMockStreamHandler(
      power,
      MockStreamHandler.inline(
        onListen: (_, sink) => sink.error(code: 'permission', message: 'no'),
      ),
    );
    await expectLater(channel.power(), emitsError(isA<UnavailableException>()));
  });
}

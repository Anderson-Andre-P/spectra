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

  test('reads the stored history since a time', () async {
    final since = DateTime.fromMillisecondsSinceEpoch(1000);
    messenger.setMockMethodCallHandler(method, (call) async {
      expect(call.method, 'history');
      expect(call.arguments, {'since': 1000});
      return [
        {'at': 1500, 'cpu': 12.5},
      ];
    });
    expect(await channel.history(since), [
      {'at': 1500, 'cpu': 12.5},
    ]);
  });

  test('history without a native side is empty', () async {
    messenger.setMockMethodCallHandler(method, null);
    expect(await channel.history(DateTime(2026)), isEmpty);
  });

  test(
    'history asks the native side to start, stop and set the flag',
    () async {
      final calls = <String>[];
      Object? args;
      messenger.setMockMethodCallHandler(method, (call) async {
        calls.add(call.method);
        args = call.arguments;
        return call.method == 'historyEnabled';
      });
      await channel.startHistory();
      await channel.stopHistory();
      expect(await channel.historyEnabled(), isTrue);
      await channel.setHistoryEnabled(false);
      expect(calls, [
        'startHistory',
        'stopHistory',
        'historyEnabled',
        'setHistoryEnabled',
      ]);
      expect(args, {'on': false});
    },
  );

  test('history flag methods without a native side are no-ops', () async {
    messenger.setMockMethodCallHandler(method, null);
    await channel.startHistory();
    await channel.stopHistory();
    await channel.setHistoryEnabled(true);
    expect(await channel.historyEnabled(), isFalse);
  });

  test('a native error on any history method is unavailable', () async {
    messenger.setMockMethodCallHandler(
      method,
      (_) async => throw PlatformException(code: 'boom'),
    );
    expect(
      channel.history(DateTime(2026)),
      throwsA(isA<UnavailableException>()),
    );
    expect(channel.startHistory(), throwsA(isA<UnavailableException>()));
    expect(channel.stopHistory(), throwsA(isA<UnavailableException>()));
    expect(channel.historyEnabled(), throwsA(isA<UnavailableException>()));
    expect(
      channel.setHistoryEnabled(true),
      throwsA(isA<UnavailableException>()),
    );
  });
}

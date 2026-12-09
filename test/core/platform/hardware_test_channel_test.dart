import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/hardware_test_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const method = MethodChannel('app.spectra/tests');
  const recording = EventChannel('app.spectra/recording');
  const keys = EventChannel('app.spectra/keys');
  const headphones = EventChannel('app.spectra/headphones');
  const channel = PlatformHardwareTestChannel();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(method, null);
    messenger.setMockStreamHandler(recording, null);
    messenger.setMockStreamHandler(keys, null);
    messenger.setMockStreamHandler(headphones, null);
  });

  Future<List<MethodCall>> record(Future<void> Function() run) async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(method, (call) async {
      calls.add(call);
      return null;
    });
    await run();
    return calls;
  }

  void expectCall(List<MethodCall> calls, String name, [Object? args]) {
    expect(calls, hasLength(1));
    expect(calls.single.method, name);
    expect(calls.single.arguments, args);
  }

  test('setTorch sends the flag', () async {
    expectCall(await record(() => channel.setTorch(true)), 'setTorch', {
      'on': true,
    });
  });

  test('playTone names the output', () async {
    final speaker = await record(() => channel.playTone(earpiece: false));
    expectCall(speaker, 'playTone', {'output': 'speaker'});
    final ear = await record(() => channel.playTone(earpiece: true));
    expectCall(ear, 'playTone', {'output': 'earpiece'});
  });

  test('argument-less methods send only their name', () async {
    expectCall(await record(channel.stopTone), 'stopTone');
    expectCall(await record(channel.vibrate), 'vibrate');
    expectCall(
      await record(channel.openBluetoothSettings),
      'openBluetoothSettings',
    );
    expectCall(await record(channel.playRecording), 'playRecording');
    expectCall(await record(channel.discardRecording), 'discardRecording');
  });

  test('authenticate sends the texts and returns the outcome', () async {
    messenger.setMockMethodCallHandler(method, (call) async {
      expect(call.method, 'authenticate');
      expect(call.arguments, {'title': 'T', 'subtitle': 'S', 'cancel': 'C'});
      return 'noneEnrolled';
    });
    expect(
      await channel.authenticate(title: 'T', subtitle: 'S', cancel: 'C'),
      'noneEnrolled',
    );
  });

  test('a null authenticate reply is unavailable', () {
    messenger.setMockMethodCallHandler(method, (_) async => null);
    expect(
      channel.authenticate(title: 'T', subtitle: 'S', cancel: 'C'),
      throwsA(isA<UnavailableException>()),
    );
  });

  test('a missing native side is unavailable', () {
    messenger.setMockMethodCallHandler(method, null);
    expect(
      channel.authenticate(title: 'T', subtitle: 'S', cancel: 'C'),
      throwsA(isA<UnavailableException>()),
    );
    expect(channel.setTorch(true), throwsA(isA<UnavailableException>()));
    expect(channel.vibrate(), throwsA(isA<UnavailableException>()));
    expect(channel.playRecording(), throwsA(isA<UnavailableException>()));
  });

  test('a platform error is unavailable', () {
    messenger.setMockMethodCallHandler(
      method,
      (_) async => throw PlatformException(code: 'no_torch'),
    );
    expect(channel.setTorch(true), throwsA(isA<UnavailableException>()));
  });

  test('record maps events and completes at the end of the stream', () async {
    messenger.setMockStreamHandler(
      recording,
      MockStreamHandler.inline(
        onListen: (_, sink) {
          sink.success({'level': 0.5, 'elapsedMs': 100});
          sink.success({'level': 0.25, 'elapsedMs': 200});
          sink.endOfStream();
        },
      ),
    );
    expect(await channel.record().toList(), [
      {'level': 0.5, 'elapsedMs': 100},
      {'level': 0.25, 'elapsedMs': 200},
    ]);
  });

  test('a recording stream error is unavailable', () {
    messenger.setMockStreamHandler(
      recording,
      MockStreamHandler.inline(
        onListen: (_, sink) => sink.error(code: 'no_mic'),
      ),
    );
    expect(channel.record(), emitsError(isA<UnavailableException>()));
  });

  test('volumeKeys emits the keys and cancelling reaches native', () async {
    var cancelled = false;
    messenger.setMockStreamHandler(
      keys,
      MockStreamHandler.inline(
        onListen: (_, sink) {
          sink.success('up');
          sink.success('down');
        },
        onCancel: (_) => cancelled = true,
      ),
    );
    final seen = <String>[];
    final sub = channel.volumeKeys().listen(seen.add);
    await Future<void>.delayed(Duration.zero);
    expect(seen, ['up', 'down']);
    await sub.cancel();
    expect(cancelled, isTrue);
  });

  test(
    'a pending playRecording resolves when discardRecording is called',
    () async {
      final pending = Completer<Object?>();
      messenger.setMockMethodCallHandler(method, (call) async {
        if (call.method == 'playRecording') return pending.future;
        pending.complete(false);
        return null;
      });
      var done = false;
      final play = channel.playRecording().then((_) => done = true);
      await Future<void>.delayed(Duration.zero);
      expect(done, isFalse);
      await channel.discardRecording();
      await play;
      expect(done, isTrue);
    },
  );

  test('cancelling record reaches native', () async {
    var cancelled = false;
    messenger.setMockStreamHandler(
      recording,
      MockStreamHandler.inline(
        onListen: (_, sink) => sink.success({'level': 0.1, 'elapsedMs': 100}),
        onCancel: (_) => cancelled = true,
      ),
    );
    final seen = <Map<String, Object?>>[];
    final sub = channel.record().listen(seen.add);
    await Future<void>.delayed(Duration.zero);
    expect(seen, hasLength(1));
    await sub.cancel();
    expect(cancelled, isTrue);
  });

  group('headphones', () {
    test('emits the values and cancelling reaches native', () async {
      var cancelled = false;
      messenger.setMockStreamHandler(
        headphones,
        MockStreamHandler.inline(
          onListen: (_, sink) {
            sink.success(false);
            sink.success(true);
          },
          onCancel: (_) => cancelled = true,
        ),
      );
      final seen = <bool>[];
      final sub = channel.headphones().listen(seen.add);
      await Future<void>.delayed(Duration.zero);
      expect(seen, [false, true]);
      await sub.cancel();
      expect(cancelled, isTrue);
    });

    test('a stream error is unavailable', () {
      messenger.setMockStreamHandler(
        headphones,
        MockStreamHandler.inline(
          onListen: (_, sink) => sink.error(code: 'no_audio'),
        ),
      );
      expect(channel.headphones(), emitsError(isA<UnavailableException>()));
    });

    test('ends when native ends the stream', () async {
      messenger.setMockStreamHandler(
        headphones,
        MockStreamHandler.inline(
          onListen: (_, sink) {
            sink.success(true);
            sink.endOfStream();
          },
        ),
      );
      expect(await channel.headphones().toList(), [true]);
    });

    test('overlapping subscriptions share one native listener', () async {
      var listens = 0;
      var cancels = 0;
      late MockStreamHandlerEventSink sink;
      messenger.setMockStreamHandler(
        headphones,
        MockStreamHandler.inline(
          onListen: (_, events) {
            listens++;
            sink = events..success(false);
          },
          onCancel: (_) => cancels++,
        ),
      );
      final older = <bool>[];
      final newer = <bool>[];
      final olderSub = channel.headphones().listen(older.add);
      await Future<void>.delayed(Duration.zero);
      final newerSub = channel.headphones().listen(newer.add);
      await Future<void>.delayed(Duration.zero);
      expect(newer, [false], reason: 'a late subscriber gets the last value');

      sink.success(true);
      await Future<void>.delayed(Duration.zero);
      expect(older, [false, true]);
      expect(newer, [false, true]);

      await olderSub.cancel();
      expect(cancels, 0, reason: 'the newer subscriber still listens');
      sink.success(false);
      await Future<void>.delayed(Duration.zero);
      expect(newer, [false, true, false]);

      await newerSub.cancel();
      expect(listens, 1);
      expect(cancels, 1);
    });

    test('listens to native again after the last subscriber left', () async {
      var listens = 0;
      messenger.setMockStreamHandler(
        headphones,
        MockStreamHandler.inline(
          onListen: (_, events) {
            listens++;
            events.success(listens.isOdd);
          },
        ),
      );
      final first = await channel.headphones().first;
      final second = await channel.headphones().first;
      expect([first, second], [true, false]);
      expect(listens, 2);
    });

    test('without a native side emits false once and closes', () async {
      expect(await channel.headphones().toList(), [false]);
    });
  });
}

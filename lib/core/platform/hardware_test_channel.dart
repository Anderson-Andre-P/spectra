import 'dart:async';

import 'package:flutter/services.dart';

import '../error/app_exception.dart';

/// Raw access to the interactive hardware tests (torch, tone, vibration,
/// recording, biometrics, volume keys). See `docs/native-contract.md`.
abstract interface class HardwareTestChannel {
  Future<void> setTorch(bool on);

  /// Plays a looping 1 kHz tone until [stopTone].
  Future<void> playTone({required bool earpiece});

  Future<void> stopTone();

  /// Plays the "short, long, short" pattern.
  Future<void> vibrate();

  Future<void> openBluetoothSettings();

  /// Listening starts a 3 s in-memory recording: `{level: 0..1, elapsedMs}`
  /// every 100 ms, then the stream closes. Cancelling stops and discards it.
  Stream<Map<String, Object?>> record();

  /// Plays the last recording; completes when playback ends.
  Future<void> playRecording();

  Future<void> discardRecording();

  /// One of `success`, `failed`, `canceled`, `noneEnrolled`, `unavailable`,
  /// `lockout`.
  Future<String> authenticate({
    required String title,
    required String subtitle,
    required String cancel,
  });

  /// `up` / `down`. While listened, the keys are consumed.
  Stream<String> volumeKeys();

  /// Whether headphones are connected: the current value, then each change.
  /// Without a native side it emits `false` once and closes.
  Stream<bool> headphones();
}

/// [HardwareTestChannel] over the `app.spectra` test channels.
final class PlatformHardwareTestChannel implements HardwareTestChannel {
  const PlatformHardwareTestChannel({
    this.method = const MethodChannel('app.spectra/tests'),
    this.recording = const EventChannel('app.spectra/recording'),
    this.keys = const EventChannel('app.spectra/keys'),
    this.headphonesChannel = const EventChannel('app.spectra/headphones'),
  });

  final MethodChannel method;
  final EventChannel recording;
  final EventChannel keys;
  final EventChannel headphonesChannel;

  Future<T?> _call<T>(String name, [Object? arguments]) async {
    try {
      return await method.invokeMethod<T>(name, arguments);
    } on MissingPluginException catch (e, s) {
      throw UnavailableException(
        'No native source for $name',
        cause: e,
        stackTrace: s,
      );
    } on PlatformException catch (e, s) {
      throw UnavailableException(e.message ?? name, cause: e, stackTrace: s);
    }
  }

  @override
  Future<void> setTorch(bool on) => _call<Object?>('setTorch', {'on': on});

  @override
  Future<void> playTone({required bool earpiece}) =>
      _call<Object?>('playTone', {'output': earpiece ? 'earpiece' : 'speaker'});

  @override
  Future<void> stopTone() => _call<Object?>('stopTone');

  @override
  Future<void> vibrate() => _call<Object?>('vibrate');

  @override
  Future<void> openBluetoothSettings() =>
      _call<Object?>('openBluetoothSettings');

  @override
  Future<void> playRecording() => _call<Object?>('playRecording');

  @override
  Future<void> discardRecording() => _call<Object?>('discardRecording');

  @override
  Future<String> authenticate({
    required String title,
    required String subtitle,
    required String cancel,
  }) async {
    final result = await _call<String>('authenticate', {
      'title': title,
      'subtitle': subtitle,
      'cancel': cancel,
    });
    if (result == null) {
      throw const UnavailableException('authenticate');
    }
    return result;
  }

  @override
  Stream<Map<String, Object?>> record() => recording
      .receiveBroadcastStream()
      .map((e) => Map<String, Object?>.from(e as Map))
      .handleError((Object e) {
        throw UnavailableException('No recording stream', cause: e);
      });

  @override
  Stream<String> volumeKeys() => keys
      .receiveBroadcastStream()
      .map((e) => e as String)
      .handleError((Object e) {
        throw UnavailableException('No volume key stream', cause: e);
      });

  /// The event-channel protocol by hand: `receiveBroadcastStream` only
  /// reports a missing native side, and here that must read as `false`.
  @override
  Stream<bool> headphones() {
    final name = headphonesChannel.name;
    final codec = headphonesChannel.codec;
    final messenger = headphonesChannel.binaryMessenger;
    final control = MethodChannel(name, codec, messenger);
    late final StreamController<bool> controller;

    UnavailableException unavailable(PlatformException e, StackTrace s) =>
        UnavailableException(
          e.message ?? 'No headphones stream',
          cause: e,
          stackTrace: s,
        );

    controller = StreamController<bool>(
      onListen: () async {
        messenger.setMessageHandler(name, (reply) async {
          if (reply == null) {
            await controller.close();
            return null;
          }
          try {
            final connected = codec.decodeEnvelope(reply);
            if (connected is bool) controller.add(connected);
          } on PlatformException catch (e, s) {
            controller.addError(unavailable(e, s));
          }
          return null;
        });
        try {
          await control.invokeMethod<void>('listen');
        } on MissingPluginException {
          messenger.setMessageHandler(name, null);
          controller.add(false);
          await controller.close();
        } on PlatformException catch (e, s) {
          controller.addError(unavailable(e, s));
        }
      },
      onCancel: () async {
        messenger.setMessageHandler(name, null);
        try {
          await control.invokeMethod<void>('cancel');
        } on MissingPluginException {
          // Nothing to cancel.
        } on PlatformException {
          // Native already stopped.
        }
      },
    );
    return controller.stream;
  }
}

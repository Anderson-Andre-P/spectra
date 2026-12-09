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

  /// One native listener is shared by every subscription; see
  /// [_HeadphonesListener].
  @override
  Stream<bool> headphones() => _HeadphonesListener.watch(headphonesChannel);
}

/// The `headphones` event channel, shared by every subscription: the first
/// subscriber starts the native listener, a later one gets the last value
/// at once and then the changes, and native is cancelled only when the last
/// one leaves. A test page that replaces another one (Próximo teste)
/// subscribes before the old page cancels, so a listener per subscription
/// would let the old cancel silence the new one.
///
/// The event-channel protocol is spoken by hand because
/// `receiveBroadcastStream` only reports a missing native side, and here
/// that must read as a single `false`.
final class _HeadphonesListener {
  _HeadphonesListener(this._channel) {
    _controller = StreamController<bool>.broadcast(
      onListen: _start,
      onCancel: _stop,
    );
  }

  /// The listener in use per channel name, while it has subscribers.
  static final _active = <String, _HeadphonesListener>{};

  static Stream<bool> watch(EventChannel channel) => Stream<bool>.multi((out) {
    final shared = _active.putIfAbsent(
      channel.name,
      () => _HeadphonesListener(channel),
    );
    final latest = shared._latest;
    if (latest != null) out.add(latest);
    final sub = shared._controller.stream.listen(
      out.add,
      onError: out.addError,
      onDone: out.close,
    );
    out.onCancel = sub.cancel;
  });

  final EventChannel _channel;
  late final StreamController<bool> _controller;
  bool? _latest;

  String get _name => _channel.name;
  BinaryMessenger get _messenger => _channel.binaryMessenger;
  MethodChannel get _control =>
      MethodChannel(_name, _channel.codec, _messenger);
  bool get _current => identical(_active[_name], this);

  Future<void> _start() async {
    _messenger.setMessageHandler(_name, (reply) async {
      if (!_current) return null;
      if (reply == null) {
        await _end();
        return null;
      }
      try {
        final connected = _channel.codec.decodeEnvelope(reply);
        if (connected is bool) _add(connected);
      } on Object catch (e, s) {
        _controller.addError(_unavailable(e, s));
      }
      return null;
    });
    try {
      await _control.invokeMethod<void>('listen');
    } on MissingPluginException {
      _add(false);
      await _end();
    } on PlatformException catch (e, s) {
      _controller.addError(_unavailable(e, s));
    }
  }

  /// The last subscriber left: stop native, unless the stream already ended.
  Future<void> _stop() async {
    if (!_current) return;
    _active.remove(_name);
    _messenger.setMessageHandler(_name, null);
    try {
      await _control.invokeMethod<void>('cancel');
    } on MissingPluginException {
      // Nothing to cancel.
    } on PlatformException {
      // Native already stopped.
    }
  }

  void _add(bool connected) {
    _latest = connected;
    _controller.add(connected);
  }

  /// Native ended the stream (or is missing): close every subscription.
  Future<void> _end() async {
    if (!_current) return;
    _active.remove(_name);
    _messenger.setMessageHandler(_name, null);
    await _controller.close();
  }

  static UnavailableException _unavailable(Object e, StackTrace s) =>
      UnavailableException(
        e is PlatformException
            ? e.message ?? 'No headphones stream'
            : 'No headphones stream',
        cause: e,
        stackTrace: s,
      );
}

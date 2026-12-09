import 'package:flutter/services.dart';

import '../error/app_exception.dart';

/// Raw access to the platform's hardware and system readings. Native sends
/// plain maps (see `docs/native-contract.md`); each feature parses its own.
abstract interface class DeviceChannel {
  /// One snapshot of [section] (`cpu`, `battery`, …).
  /// Throws [UnavailableException] when the platform has no source for it.
  Future<Map<String, Object?>> read(String section);

  /// Live sensor values, merged into one map about twice a second.
  Stream<Map<String, Object?>> sensors();

  /// Opens the system location settings. A no-op where there is no such screen.
  Future<void> openLocationSettings();

  /// The points the background service stored at or after [since], oldest
  /// first (see `docs/native-contract.md`). Empty when there are none.
  Future<List<Map<String, Object?>>> history(DateTime since);

  /// Starts the background history service, if the flag is on.
  Future<void> startHistory();

  Future<void> stopHistory();

  /// Whether the user wants the history recorded in the background.
  Future<bool> historyEnabled();

  Future<void> setHistoryEnabled(bool on);
}

/// [DeviceChannel] over the `app.spectra` method and event channels.
final class PlatformDeviceChannel implements DeviceChannel {
  const PlatformDeviceChannel({
    this.method = const MethodChannel('app.spectra/device'),
    this.events = const EventChannel('app.spectra/sensors'),
  });

  final MethodChannel method;
  final EventChannel events;

  @override
  Future<Map<String, Object?>> read(String section) async {
    try {
      final raw = await method.invokeMapMethod<String, Object?>('read', {
        'section': section,
      });
      return raw ?? const {};
    } on MissingPluginException catch (e, s) {
      throw UnavailableException(
        'No native source for $section',
        cause: e,
        stackTrace: s,
      );
    } on PlatformException catch (e, s) {
      throw UnavailableException(e.message ?? section, cause: e, stackTrace: s);
    }
  }

  @override
  Future<void> openLocationSettings() async {
    try {
      await method.invokeMethod<bool>('openLocationSettings');
    } on MissingPluginException {
      // No native side (iOS): nothing to open.
    } on PlatformException {
      // The settings screen could not be opened; the caller has no fallback.
    }
  }

  @override
  Future<List<Map<String, Object?>>> history(DateTime since) async {
    try {
      final raw = await method.invokeListMethod<Object?>('history', {
        'since': since.millisecondsSinceEpoch,
      });
      return [
        for (final e in raw ?? const <Object?>[])
          if (e is Map) Map<String, Object?>.from(e),
      ];
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e, s) {
      throw UnavailableException(
        e.message ?? 'history',
        cause: e,
        stackTrace: s,
      );
    }
  }

  Future<void> _call(String name, [Object? arguments]) async {
    try {
      await method.invokeMethod<bool>(name, arguments);
    } on MissingPluginException {
      // No native side (iOS): nothing to do.
    } on PlatformException catch (e, s) {
      throw UnavailableException(e.message ?? name, cause: e, stackTrace: s);
    }
  }

  @override
  Future<void> startHistory() => _call('startHistory');

  @override
  Future<void> stopHistory() => _call('stopHistory');

  @override
  Future<bool> historyEnabled() async {
    try {
      return await method.invokeMethod<bool>('historyEnabled') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e, s) {
      throw UnavailableException(
        e.message ?? 'historyEnabled',
        cause: e,
        stackTrace: s,
      );
    }
  }

  @override
  Future<void> setHistoryEnabled(bool on) =>
      _call('setHistoryEnabled', {'on': on});

  @override
  Stream<Map<String, Object?>> sensors() => events
      .receiveBroadcastStream()
      .map((e) => Map<String, Object?>.from(e as Map))
      .handleError((Object e) {
        throw UnavailableException('No sensor stream', cause: e);
      });
}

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
  Stream<Map<String, Object?>> sensors() => events
      .receiveBroadcastStream()
      .map((e) => Map<String, Object?>.from(e as Map))
      .handleError((Object e) {
        throw UnavailableException('No sensor stream', cause: e);
      });
}

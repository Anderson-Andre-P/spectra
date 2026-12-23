import 'dart:async';

import 'package:flutter/services.dart';

import '../error/app_exception.dart';

/// Raw access to the radio, camera and haptic tests (Wi-Fi scan, GPS, SIM
/// signal, power button, system camera, haptic effects). See
/// `docs/native-contract.md`. A missing native side or a native error is an
/// [UnavailableException].
abstract interface class SignalTestChannel {
  /// The networks seen by a scan, as `{ssid, rssi, frequencyMhz, secured,
  /// connected}`, strongest first.
  Future<List<Map<String, Object?>>> wifiScan();

  /// `ok`, `cancelled` or `unavailable`, when the system camera closes.
  Future<String> captureImage({required bool front});

  /// One of `tick`, `light`, `medium`, `strong`, `double`.
  Future<void> haptic(String effect);

  /// `{latitude, longitude, accuracyM, satellitesVisible, satellitesUsed}`.
  Stream<Map<String, Object?>> gps();

  /// Whether a Bluetooth scan needs the location permission (before Android
  /// 12) instead of `BLUETOOTH_SCAN`.
  Future<bool> bluetoothNeedsLocation();

  /// While listened, the devices around as `{name, address, rssi, kind}`,
  /// strongest first, on each change; closes when the scan ends. The address
  /// arrives masked.
  Stream<List<Map<String, Object?>>> bluetooth();

  /// One `{slot, carrier, technology, dbm, roaming, esim}` per SIM, on each
  /// change.
  Stream<List<Map<String, Object?>>> sim();

  /// `screenOff` / `screenOn`.
  Stream<String> power();
}

/// [SignalTestChannel] over the `app.spectra` signal channels.
final class PlatformSignalTestChannel implements SignalTestChannel {
  const PlatformSignalTestChannel({
    this.method = const MethodChannel('app.spectra/signals'),
    this.tests = const MethodChannel('app.spectra/tests'),
    this.gpsChannel = const EventChannel('app.spectra/gps'),
    this.simChannel = const EventChannel('app.spectra/sim'),
    this.bluetoothChannel = const EventChannel('app.spectra/bluetooth'),
    this.powerChannel = const EventChannel('app.spectra/power'),
  });

  final MethodChannel method;
  final MethodChannel tests;
  final EventChannel gpsChannel;
  final EventChannel simChannel;
  final EventChannel bluetoothChannel;
  final EventChannel powerChannel;

  Future<T?> _call<T>(
    MethodChannel channel,
    String name, [
    Object? args,
  ]) async {
    try {
      return await channel.invokeMethod<T>(name, args);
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
  Future<List<Map<String, Object?>>> wifiScan() async {
    final raw = await _call<List<Object?>>(method, 'wifiScan');
    if (raw == null) throw const UnavailableException('wifiScan');
    return [for (final e in raw) Map<String, Object?>.from(e! as Map)];
  }

  @override
  Future<String> captureImage({required bool front}) async {
    final outcome = await _call<String>(method, 'captureImage', {
      'facing': front ? 'front' : 'rear',
    });
    if (outcome == null) throw const UnavailableException('captureImage');
    return outcome;
  }

  @override
  Future<void> haptic(String effect) =>
      _call<Object?>(tests, 'haptic', {'effect': effect});

  Stream<T> _stream<T>(EventChannel channel, T Function(Object? e) read) =>
      channel.receiveBroadcastStream().map(read).handleError((Object e) {
        throw UnavailableException('No ${channel.name} stream', cause: e);
      });

  @override
  Stream<Map<String, Object?>> gps() =>
      _stream(gpsChannel, (e) => Map<String, Object?>.from(e! as Map));

  @override
  Future<bool> bluetoothNeedsLocation() async =>
      await _call<bool>(method, 'bluetoothNeedsLocation') ?? false;

  @override
  Stream<List<Map<String, Object?>>> bluetooth() => _stream(
    bluetoothChannel,
    (e) => [
      for (final device in e! as List) Map<String, Object?>.from(device as Map),
    ],
  );

  @override
  Stream<List<Map<String, Object?>>> sim() => _stream(
    simChannel,
    (e) => [
      for (final sim in e! as List) Map<String, Object?>.from(sim as Map),
    ],
  );

  @override
  Stream<String> power() => _stream(powerChannel, (e) => e! as String);
}

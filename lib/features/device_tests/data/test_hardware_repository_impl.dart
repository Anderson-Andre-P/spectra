import '../../../core/platform/device_channel.dart';
import '../../../core/platform/hardware_test_channel.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/repositories/test_hardware_repository.dart';

/// Maps the raw channels onto the test hardware port. Unknown strings read
/// as `null`; an unknown biometric code reads as [BiometricOutcome.failed].
final class TestHardwareRepositoryImpl implements TestHardwareRepository {
  TestHardwareRepositoryImpl(this._hardware, this._device);

  final HardwareTestChannel _hardware;
  final DeviceChannel _device;

  @override
  Future<void> run(OutputCommand c) => switch (c) {
    TorchSet(:final on) => _hardware.setTorch(on),
    ToneStarted(:final output) => _hardware.playTone(
      earpiece: output == ToneOutput.earpiece,
    ),
    ToneStopped() => _hardware.stopTone(),
    VibrationStarted() => _hardware.vibrate(),
    BluetoothSettingsOpened() => _hardware.openBluetoothSettings(),
  };

  @override
  Stream<RecordingLevel> record() => _hardware.record().map(
    (m) => RecordingLevel(
      level: _double(m['level']) ?? 0,
      elapsed: Duration(milliseconds: _double(m['elapsedMs'])?.round() ?? 0),
    ),
  );

  @override
  Future<void> playRecording() => _hardware.playRecording();

  @override
  Future<void> discardRecording() => _hardware.discardRecording();

  @override
  Future<BiometricOutcome> authenticate(BiometricPromptText t) async {
    final code = await _hardware.authenticate(
      title: t.title,
      subtitle: t.subtitle,
      cancel: t.cancel,
    );
    return BiometricOutcome.values.asNameMap()[code] ?? BiometricOutcome.failed;
  }

  @override
  Stream<VolumeKey> volumeKeys() => _hardware
      .volumeKeys()
      .map(
        (k) => switch (k) {
          'up' => VolumeKey.up,
          'down' => VolumeKey.down,
          _ => null,
        },
      )
      .where((k) => k != null)
      .cast<VolumeKey>();

  @override
  Stream<bool> headphones() => _hardware.headphones();

  @override
  Stream<SensorSample> sensors() => _device.sensors().map(
    (m) => SensorSample(
      lux: _first(m['light']),
      proximityCm: _first(m['proximity']),
      acceleration: _vector(m['accelerometer']),
    ),
  );

  @override
  Future<double?> proximityMaxCm() async =>
      _double((await _device.read('sensors'))['proximityMaxCm']);

  @override
  Future<ChargingReading> charging() async {
    final m = await _device.read('battery');
    return ChargingReading(
      plugged: switch (m['plugged']) {
        'none' => false,
        'ac' || 'usb' || 'wireless' => true,
        _ => null,
      },
      currentUa: _double(m['currentUa'])?.round(),
      voltageMv: _double(m['voltageMv'])?.round(),
      levelPercent: _double(m['levelPercent'])?.round(),
    );
  }

  @override
  Future<bool?> bluetoothOn() async {
    final bluetooth = (await _device.read('wireless'))['bluetooth'];
    if (bluetooth is! Map) return null;
    final enabled = bluetooth['enabled'];
    return enabled is bool ? enabled : null;
  }

  static double? _double(Object? v) => v is num ? v.toDouble() : null;

  static double? _first(Object? v) =>
      v is List && v.isNotEmpty ? _double(v.first) : null;

  static List<double>? _vector(Object? v) {
    if (v is! List || v.length < 3) return null;
    final out = v.take(3).map(_double).toList();
    return out.contains(null) ? null : out.cast<double>();
  }
}

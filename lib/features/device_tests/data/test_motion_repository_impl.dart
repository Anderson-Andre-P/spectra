import 'dart:async';

import '../../../core/error/app_exception.dart';
import '../../../core/platform/device_channel.dart';
import '../../../core/platform/signal_test_channel.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/repositories/test_motion_repository.dart';
import 'models/signal_models.dart';

/// Derives the compass, gyroscope and orientation from the sensors stream
/// (each event carries the latest value of every sensor), and the screen
/// events from the power stream. A sensor the phone lacks is an
/// [UnavailableException] on its stream.
final class TestMotionRepositoryImpl implements TestMotionRepository {
  TestMotionRepositoryImpl(this._device, this._signals);

  final DeviceChannel _device;
  final SignalTestChannel _signals;

  /// Emits what [read] derives from each sensors event. The stream errors
  /// with [UnavailableException] when [has] says the sensors are missing in
  /// [_misses] events in a row (the phone lacks them); a [read] that
  /// returns `null` for other reasons (a vertical field) just skips.
  Stream<T> _derive<T>(
    bool Function(Map<String, Object?> m) has,
    T? Function(Map<String, Object?> m) read,
  ) async* {
    var misses = 0;
    await for (final m in _device.sensors()) {
      if (!has(m)) {
        if (++misses >= _misses) {
          throw const UnavailableException('The phone lacks the sensor');
        }
        continue;
      }
      misses = 0;
      final value = read(m);
      if (value != null) yield value;
    }
  }

  static const _misses = 3;

  static Vector3? _gravity(Map<String, Object?> m) =>
      // Gravity is cleaner than raw acceleration; fall back to it.
      vector3From(m['gravity']) ?? vector3From(m['accelerometer']);

  @override
  Stream<CompassReading> compass() => _derive(
    (m) => vector3From(m['magnetometer']) != null && _gravity(m) != null,
    (m) => compassFrom(vector3From(m['magnetometer'])!, _gravity(m)!),
  );

  @override
  Stream<GyroReading> gyroscope() =>
      _derive((m) => vector3From(m['gyroscope']) != null, (m) {
        final v = vector3From(m['gyroscope'])!;
        return GyroReading(x: v.x, y: v.y, z: v.z);
      });

  @override
  Stream<ScreenOrientation> orientation() => _derive(
    (m) => _gravity(m) != null,
    (m) => orientationFrom(_gravity(m)!),
  ).distinct();

  @override
  Stream<ScreenPowerEvent> powerButton() => _signals
      .power()
      .map(powerEventFrom)
      .where((e) => e != null)
      .cast<ScreenPowerEvent>();
}

import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// How far the compass can be trusted, from how plausible the magnetic field
/// strength is (the Earth's is about 25-65 µT).
enum CompassAccuracy { high, medium, low }

/// The magnetic field, in µT, per axis of the phone.
typedef Vector3 = ({double x, double y, double z});

/// The compass: [headingDeg] is 0..360 clockwise from magnetic north, where
/// the top of the phone points.
final class CompassReading extends Equatable {
  const CompassReading({
    required this.headingDeg,
    required this.fieldUt,
    required this.accuracy,
  });

  final double headingDeg;

  /// Magnetic field strength in µT.
  final double fieldUt;
  final CompassAccuracy accuracy;

  /// The nearest of N, NE, E, SE, S, SW, W, NW.
  String get cardinal => const [
    'N',
    'NE',
    'E',
    'SE',
    'S',
    'SW',
    'W',
    'NW',
  ][((headingDeg + 22.5) % 360 ~/ 45)];

  @override
  List<Object?> get props => [headingDeg, fieldUt, accuracy];
}

/// The rotation rate in rad/s around each axis of the phone.
final class GyroReading extends Equatable {
  const GyroReading({required this.x, required this.y, required this.z});

  final double x;
  final double y;
  final double z;

  /// The overall rotation rate in rad/s.
  double get rate => math.sqrt(x * x + y * y + z * z);

  @override
  List<Object?> get props => [x, y, z];
}

/// How the phone is held.
enum ScreenOrientation {
  portrait,

  /// Top of the phone turned to the left.
  landscapeLeft,
  reversePortrait,

  /// Top of the phone turned to the right.
  landscapeRight,

  /// Lying on a table (or held face up/down): the screen has no side.
  flat,
}

/// The screen turned on or off, e.g. by the power button.
enum PowerButtonEvent { screenOff, screenOn }

const _minField = 10.0;

/// The field strength bucket: a phone near a magnet or a speaker reads far
/// from the Earth's field, and a compass there is wrong.
CompassAccuracy compassAccuracy(double fieldUt) {
  if (fieldUt >= 25 && fieldUt <= 65) return CompassAccuracy.high;
  if (fieldUt >= 15 && fieldUt <= 80) return CompassAccuracy.medium;
  return CompassAccuracy.low;
}

/// The heading from the magnetic field [magnetic] and the gravity (or
/// acceleration) [gravity], both in the phone's frame; the same maths as
/// `SensorManager.getRotationMatrix` and `getOrientation`. `null` when there
/// is no usable field, no gravity, or they are parallel.
CompassReading? compassFrom(Vector3 magnetic, Vector3 gravity) {
  final field = math.sqrt(
    magnetic.x * magnetic.x + magnetic.y * magnetic.y + magnetic.z * magnetic.z,
  );
  final g = math.sqrt(
    gravity.x * gravity.x + gravity.y * gravity.y + gravity.z * gravity.z,
  );
  if (field < _minField || g < 1) return null;
  // East: magnetic x gravity.
  final hx = magnetic.y * gravity.z - magnetic.z * gravity.y;
  final hy = magnetic.z * gravity.x - magnetic.x * gravity.z;
  final hz = magnetic.x * gravity.y - magnetic.y * gravity.x;
  final h = math.sqrt(hx * hx + hy * hy + hz * hz);
  // Parallel vectors (the field is mostly vertical): no horizontal north.
  if (h < 0.1 * field * g) return null;
  // North: gravity x east.
  final ny = gravity.z * hx - gravity.x * hz;
  final azimuth = math.atan2(hy, ny);
  final deg = (azimuth * 180 / math.pi + 360) % 360;
  return CompassReading(
    headingDeg: deg,
    fieldUt: field,
    accuracy: compassAccuracy(field),
  );
}

/// The orientation from [gravity] (acceleration while still): the axis most
/// of it falls on says which side is down.
ScreenOrientation orientationFrom(Vector3 gravity) {
  final ax = gravity.x.abs();
  final ay = gravity.y.abs();
  final az = gravity.z.abs();
  if (az > ax && az > ay && az > 7.5) return ScreenOrientation.flat;
  if (ax < 3 && ay < 3) return ScreenOrientation.flat;
  if (ay >= ax) {
    return gravity.y > 0
        ? ScreenOrientation.portrait
        : ScreenOrientation.reversePortrait;
  }
  return gravity.x > 0
      ? ScreenOrientation.landscapeLeft
      : ScreenOrientation.landscapeRight;
}

import 'package:equatable/equatable.dart';

/// One camera of the phone.
final class CameraLens extends Equatable {
  const CameraLens({
    required this.id,
    this.facing,
    this.megapixels,
    this.aperture,
    this.focalLengthMm,
    this.hasOis,
    this.hasFlash,
    this.maxVideo,
    this.hasRaw,
    this.hardwareLevel,
    this.focalLength35Mm,
    this.fieldOfViewDeg,
    this.hasAutofocus,
    this.hasManualSensor,
    this.hasBurst,
    this.hasHdr,
  });

  final String id;

  /// `back`, `front` or `external`.
  final String? facing;
  final double? megapixels;
  final double? aperture;
  final double? focalLengthMm;
  final bool? hasOis;
  final bool? hasFlash;
  final String? maxVideo;
  final bool? hasRaw;

  /// `legacy`, `limited`, `full`, `level_3` or `external`.
  final String? hardwareLevel;

  /// The focal length as a full-frame camera would need it (35 mm
  /// equivalent), from the focal length and the sensor size.
  final double? focalLength35Mm;

  /// The diagonal field of view in degrees.
  final double? fieldOfViewDeg;

  /// `false` for a fixed-focus lens.
  final bool? hasAutofocus;
  final bool? hasManualSensor;
  final bool? hasBurst;

  /// 10-bit dynamic range capture (API 33+).
  final bool? hasHdr;

  @override
  List<Object?> get props => [
    id,
    facing,
    megapixels,
    aperture,
    focalLengthMm,
    hasOis,
    hasFlash,
    maxVideo,
    hasRaw,
    hardwareLevel,
    focalLength35Mm,
    fieldOfViewDeg,
    hasAutofocus,
    hasManualSensor,
    hasBurst,
    hasHdr,
  ];
}

/// Every camera the system lists.
final class CameraInfo extends Equatable {
  const CameraInfo({this.cameras = const []});

  final List<CameraLens> cameras;

  /// The back camera with the most megapixels (the main one).
  CameraLens? get main => _best('back');

  CameraLens? get front => _best('front');

  CameraLens? _best(String facing) {
    CameraLens? best;
    for (final c in cameras) {
      if (c.facing != facing) continue;
      if (best == null || (c.megapixels ?? 0) > (best.megapixels ?? 0)) {
        best = c;
      }
    }
    return best;
  }

  bool get hasFlash => cameras.any((c) => c.hasFlash ?? false);

  bool get hasRaw => cameras.any((c) => c.hasRaw ?? false);

  bool get hasManualSensor => cameras.any((c) => c.hasManualSensor ?? false);

  bool get hasBurst => cameras.any((c) => c.hasBurst ?? false);

  bool get hasHdr => cameras.any((c) => c.hasHdr ?? false);

  @override
  List<Object?> get props => [cameras];
}

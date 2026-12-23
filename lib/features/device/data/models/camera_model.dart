import '../../domain/entities/camera_info.dart';
import 'map_reader.dart';

/// Builds a [CameraInfo] from the native `camera` section.
CameraInfo cameraFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return CameraInfo(
    cameras: [
      for (final c in m.maps('cameras'))
        if (c.str('id') case final id?)
          CameraLens(
            id: id,
            facing: c.str('facing'),
            megapixels: c.decimal('megapixels'),
            aperture: c.decimal('aperture'),
            focalLengthMm: c.decimal('focalLengthMm'),
            hasOis: c.boolean('hasOis'),
            hasFlash: c.boolean('hasFlash'),
            maxVideo: c.str('maxVideo'),
            hasRaw: c.boolean('hasRaw'),
            hardwareLevel: c.str('hardwareLevel'),
            focalLength35Mm: c.decimal('focalLength35Mm'),
            fieldOfViewDeg: c.decimal('fieldOfViewDeg'),
            hasAutofocus: c.boolean('hasAutofocus'),
            hasManualSensor: c.boolean('hasManualSensor'),
            hasBurst: c.boolean('hasBurst'),
            hasHdr: c.boolean('hasHdr'),
          ),
    ],
  );
}

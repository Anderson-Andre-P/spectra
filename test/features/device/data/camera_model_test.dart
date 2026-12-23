import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/camera_model.dart';

void main() {
  final cam = cameraFromMap({
    'cameras': [
      {'id': '0', 'facing': 'back', 'megapixels': 12.0, 'hasFlash': true},
      {'id': '2', 'facing': 'back', 'megapixels': 50.0, 'aperture': 1.68},
      {'id': '1', 'facing': 'front', 'megapixels': 10.5},
      {'facing': 'back'},
    ],
  });

  test('skips a camera without an id', () {
    expect(cam.cameras, hasLength(3));
  });

  test('picks the main back and the front camera', () {
    expect(cam.main?.id, '2');
    expect(cam.main?.aperture, 1.68);
    expect(cam.front?.id, '1');
  });

  test('knows flash and raw support', () {
    expect(cam.hasFlash, isTrue);
    expect(cam.hasRaw, isFalse);
  });

  test('no cameras gives no main camera', () {
    expect(cameraFromMap({}).main, isNull);
  });

  test('reads the field of view, focus and capabilities', () {
    final c = cameraFromMap({
      'cameras': [
        {
          'id': '0',
          'focalLength35Mm': 24.0,
          'fieldOfViewDeg': 84,
          'hasAutofocus': false,
          'hasManualSensor': true,
          'hasBurst': true,
          'hasHdr': true,
        },
        {'id': '1'},
      ],
    });
    final lens = c.cameras.first;
    expect(lens.focalLength35Mm, 24);
    expect(lens.fieldOfViewDeg, 84);
    expect(lens.hasAutofocus, isFalse);
    expect(c.hasManualSensor, isTrue);
    expect(c.hasBurst, isTrue);
    expect(c.hasHdr, isTrue);
    expect(c.cameras.last.hasAutofocus, isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:spectra/features/device/domain/entities/camera_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/camera_page.dart';
import 'package:spectra/features/device/presentation/widgets/lens_card.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'pt_BR');
  tearDown(() => Intl.defaultLocale = null);

  test('summarises a lens', () {
    expect(
      CameraPage.lensSummary(
        const DeviceStringsPt(),
        const CameraLens(id: '0', megapixels: 50, aperture: 1.68, hasOis: true),
      ),
      '50 MP · f/1,68 · OIS',
    );
    expect(
      CameraPage.lensSummary(
        const DeviceStringsPt(),
        const CameraLens(id: '1', megapixels: 5.2),
      ),
      '5,2 MP',
    );
  });

  test('details what a lens shoots with', () {
    expect(
      CameraPage.lensDetail(
        const DeviceStringsPt(),
        const CameraLens(id: '0', aperture: 1.68, focalLengthMm: 6.9),
      ),
      'f/1,68 · 6,9 mm',
    );
    expect(
      CameraPage.lensDetail(const DeviceStringsPt(), const CameraLens(id: '0')),
      isEmpty,
    );
  });

  const info = CameraInfo(
    cameras: [
      CameraLens(
        id: '0',
        facing: 'back',
        megapixels: 50,
        aperture: 1.68,
        hasOis: true,
        hasFlash: true,
        hasRaw: true,
        maxVideo: '8K a 30 fps',
        hardwareLevel: 'level_3',
      ),
      CameraLens(id: '2', facing: 'back', megapixels: 48),
      CameraLens(id: '1', facing: 'front', megapixels: 10.5),
    ],
  );

  testBothThemes('camera has one card per lens and the system support', (
    tester,
    dark,
  ) async {
    const s = DeviceStringsPt();
    await pumpSection<CameraInfo>(
      tester,
      info,
      CameraPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(LensCard), findsNWidgets(3));
    expect(find.text(s.main), findsOneWidget);
    expect(find.text(s.back(2)), findsOneWidget);
    expect(find.text(s.front), findsOneWidget);
    // The badge of each lens.
    expect(find.text('50'), findsOneWidget);
    expect(find.text('48'), findsOneWidget);
    expect(find.text('10,5'), findsOneWidget);
    expect(find.text('f/1,68'), findsOneWidget);
    // The main lens' chips and the camera system's chips.
    expect(find.text(s.ois), findsOneWidget);
    expect(find.text('8K a 30 fps'), findsNWidgets(2));
    expect(find.text(s.hardwareLevel(s.level3)), findsOneWidget);
    expect(find.textContaining(s.raw), findsNWidgets(2));
    expect(find.textContaining(s.frontCameras(1)), findsOneWidget);
  });

  testBothThemes('camera shows no lens card without cameras', (
    tester,
    dark,
  ) async {
    await pumpSection<CameraInfo>(
      tester,
      const CameraInfo(),
      CameraPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(LensCard), findsNothing);
  });

  test('names a rear lens by how wide it sees against the main one', () {
    const s = DeviceStringsPt();
    const main = CameraLens(id: '0', focalLength35Mm: 24);
    const wide = CameraLens(id: '1', focalLength35Mm: 14);
    const tele = CameraLens(id: '2', focalLength35Mm: 70);
    const same = CameraLens(id: '3', focalLength35Mm: 26);
    expect(CameraPage.rearName(s, main, main, 1), s.main);
    expect(CameraPage.rearName(s, wide, main, 2), s.ultrawide);
    expect(CameraPage.rearName(s, tele, main, 3), s.telephoto);
    expect(CameraPage.rearName(s, same, main, 4), s.back(4));
    expect(
      CameraPage.rearName(s, const CameraLens(id: '5'), main, 5),
      s.back(5),
    );
  });
}

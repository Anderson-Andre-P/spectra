import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:spectra/features/device/domain/entities/camera_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/pages/camera_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'pt_BR');
  tearDown(() => Intl.defaultLocale = null);

  test('summarises a lens', () {
    expect(
      CameraPage.lensSummary(
        const CameraLens(id: '0', megapixels: 50, aperture: 1.68, hasOis: true),
      ),
      '50 MP · f/1,68 · OIS',
    );
    expect(
      CameraPage.lensSummary(const CameraLens(id: '1', megapixels: 5.2)),
      '5,2 MP',
    );
  });

  testBothThemes('camera lists the lenses and the system support', (
    tester,
    dark,
  ) async {
    await pumpSection<CameraInfo>(
      tester,
      const CameraInfo(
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
      ),
      CameraPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text(DeviceStrings.main), findsOneWidget);
    expect(find.text('50 MP · f/1,68 · OIS'), findsOneWidget);
    expect(find.text(DeviceStrings.back(2)), findsOneWidget);
    expect(find.text(DeviceStrings.front), findsOneWidget);
    expect(find.text('8K a 30 fps'), findsOneWidget);
    expect(find.text(DeviceStrings.level3), findsOneWidget);
  });
}

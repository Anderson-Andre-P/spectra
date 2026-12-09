import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/storage_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  testBothThemes('storage shows used, free and the setup', (
    tester,
    dark,
  ) async {
    await pumpSection<StorageInfo>(
      tester,
      const StorageInfo(
        totalBytes: 240000000000,
        freeBytes: 114000000000,
        fileSystem: 'f2fs',
        encryption: 'FBE',
        hasSdCard: false,
      ),
      StoragePage(onBack: () {}),
      dark: dark,
    );
    expect(find.text('126 GB', findRichText: true), findsOneWidget);
    expect(find.text('de 256 GB'), findsOneWidget);
    expect(find.text('114 GB', findRichText: true), findsOneWidget);
    expect(find.text('48% disponível'), findsOneWidget);
    expect(find.text('f2fs'), findsOneWidget);
    expect(find.text(const DeviceStringsPt().notAvailable), findsOneWidget);
  });
}

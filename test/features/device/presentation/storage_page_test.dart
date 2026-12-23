import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_donut_chart.dart';
import 'package:spectra/core/widgets/app_segment_bar.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/storage_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  const strings = DeviceStringsPt();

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
    expect(find.byType(AppDonutChart), findsOneWidget);
    // The donut centre gives the figure and its unit, the legend the shares.
    expect(find.text('126'), findsOneWidget);
    expect(find.text(strings.usedUnit('GB')), findsOneWidget);
    expect(find.text('126 GB'), findsOneWidget);
    expect(find.text('256 GB'), findsOneWidget);
    expect(find.text('114 GB'), findsOneWidget);
    expect(find.text('48%'), findsOneWidget);
    expect(find.text('53%'), findsOneWidget);
    expect(find.text('f2fs'), findsOneWidget);
    expect(find.text(strings.notAvailable), findsOneWidget);
    // No SD card data: no SD card card.
    expect(find.byType(AppSegmentBar), findsNothing);
  });

  testBothThemes('storage adds a card for the SD card when it reports', (
    tester,
    dark,
  ) async {
    await pumpSection<StorageInfo>(
      tester,
      const StorageInfo(
        totalBytes: 128000000000,
        freeBytes: 64000000000,
        hasSdCard: true,
        sdTotalBytes: 32000000000,
        sdFreeBytes: 24000000000,
      ),
      StoragePage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(AppSegmentBar), findsOneWidget);
    expect(find.text(strings.sdCard.toUpperCase()), findsNWidgets(2));
    expect(find.text('25%'), findsOneWidget);
  });

  testBothThemes('storage shows a dash when the phone gives no figure', (
    tester,
    dark,
  ) async {
    await pumpSection<StorageInfo>(
      tester,
      const StorageInfo(),
      StoragePage(onBack: () {}),
      dark: dark,
    );
    expect(find.text('—'), findsWidgets);
  });
}

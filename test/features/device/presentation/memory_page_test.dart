import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/memory_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  testBothThemes('memory shows use against the size it is sold as', (
    tester,
    dark,
  ) async {
    await pumpSection<MemoryInfo>(
      tester,
      const MemoryInfo(
        totalBytes: 11200000000,
        availableBytes: 6000000000,
        cachedBytes: 2900000000,
        swapTotalBytes: 4000000000,
        swapFreeBytes: 3200000000,
        perAppLimitMb: 512,
      ),
      MemoryPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text('5,2 GB', findRichText: true), findsWidgets);
    expect(find.text('de 12 GB'), findsOneWidget);
    expect(find.text('800 MB', findRichText: true), findsOneWidget);
    expect(find.text('de 4,0 GB'), findsOneWidget);
    expect(find.text('512 MB'), findsOneWidget);
  });

  testBothThemes('memory with no swap shows no swap total', (
    tester,
    dark,
  ) async {
    await pumpSection<MemoryInfo>(
      tester,
      const MemoryInfo(
        totalBytes: 4000000000,
        availableBytes: 1000000000,
        swapTotalBytes: 0,
        swapFreeBytes: 0,
      ),
      MemoryPage(onBack: () {}),
      dark: dark,
    );
    expect(
      find.text(const DeviceStringsPt().swap.toUpperCase()),
      findsOneWidget,
    );
    expect(find.textContaining('de 0'), findsNothing);
  });
}

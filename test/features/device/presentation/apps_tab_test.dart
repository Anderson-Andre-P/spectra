import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/installed_app.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/apps_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  testBothThemes('lists each app with version, target and size', (
    tester,
    dark,
  ) async {
    await pumpSection<List<InstalledApp>>(
      tester,
      const [
        InstalledApp(
          name: 'Chrome',
          packageName: 'com.android.chrome',
          versionName: '131.0',
          targetSdk: 35,
          sizeBytes: 312000000,
        ),
        InstalledApp(name: 'Gmail', packageName: 'com.google.android.gm'),
      ],
      const Scaffold(body: AppsTab()),
      dark: dark,
    );
    expect(find.text('Chrome'), findsOneWidget);
    expect(find.text('v131.0 · API alvo 35 · 312 MB'), findsOneWidget);
    expect(find.text('Gmail'), findsOneWidget);
    expect(find.byKey(const ValueKey('com.android.chrome')), findsOneWidget);
  });

  testBothThemes('says so when there are no apps', (tester, dark) async {
    await pumpSection<List<InstalledApp>>(
      tester,
      const [],
      const Scaffold(body: AppsTab()),
      dark: dark,
    );
    expect(find.text(const DeviceStringsPt().appsEmptyTitle), findsOneWidget);
  });
}

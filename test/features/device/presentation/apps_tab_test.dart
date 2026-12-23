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
    expect(find.text('Chrome'), findsNWidgets(2)); // largest and list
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

  testBothThemes('summarises user, system and Flutter apps and the largest', (
    tester,
    dark,
  ) async {
    await pumpSection<List<InstalledApp>>(
      tester,
      const [
        InstalledApp(
          name: 'Big',
          packageName: 'a',
          sizeBytes: 900000000,
          isSystem: false,
          isFlutter: true,
        ),
        InstalledApp(
          name: 'Small',
          packageName: 'b',
          sizeBytes: 1000000,
          isSystem: true,
          isFlutter: false,
        ),
      ],
      const Scaffold(body: AppsTab()),
      dark: dark,
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('50%'), findsNWidgets(3));
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('900 MB'), findsNWidgets(2)); // bar row and list
    expect(find.byKey(const ValueKey('a')), findsOneWidget);
  });

  testBothThemes('hides the Flutter count when it cannot be told', (
    tester,
    dark,
  ) async {
    await pumpSection<List<InstalledApp>>(
      tester,
      const [InstalledApp(name: 'X', packageName: 'x', isSystem: false)],
      const Scaffold(body: AppsTab()),
      dark: dark,
    );
    expect(find.text('Flutter'), findsNothing);
  });

  test('the largest list keeps the five biggest sized apps', () {
    final apps = [
      for (var i = 1; i <= 7; i++)
        InstalledApp(name: '$i', packageName: '$i', sizeBytes: i * 10),
      const InstalledApp(name: 'none', packageName: 'n'),
    ];
    expect(AppsTab.largest(apps).map((a) => a.name), ['7', '6', '5', '4', '3']);
  });
}

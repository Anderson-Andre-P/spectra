import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/system_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/pages/system_info_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words the bootloader and SELinux states', () {
    expect(SystemInfoTab.bootloader('locked'), DeviceStrings.locked);
    expect(SystemInfoTab.bootloader('unlocked'), DeviceStrings.unlocked);
    expect(SystemInfoTab.bootloader(null), DeviceStrings.unavailable);
    expect(SystemInfoTab.selinux('enforcing'), DeviceStrings.enforcing);
    expect(SystemInfoTab.selinux('permissive'), DeviceStrings.permissive);
    expect(SystemInfoTab.selinux('x'), DeviceStrings.unavailable);
  });

  testBothThemes('shows Android, security and uptime', (tester, dark) async {
    await pumpSection<SystemInfo>(
      tester,
      const SystemInfo(
        androidVersion: '15',
        apiLevel: 35,
        securityPatch: '2025-11-05',
        kernel: '6.1.99-android14',
        bootloader: 'locked',
        isRooted: false,
        selinux: 'enforcing',
        uptimeMs: 307800000,
      ),
      const Scaffold(body: SystemInfoTab()),
      dark: dark,
    );
    expect(find.text('15'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
    expect(find.text('6.1.99-android14'), findsOneWidget);
    expect(find.text(DeviceStrings.locked), findsOneWidget);
    expect(find.text(DeviceStrings.notDetected), findsOneWidget);
    expect(find.text('3 d 13 h'), findsOneWidget);
  });
}

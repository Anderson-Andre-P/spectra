import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/system_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/system_info_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words the bootloader and SELinux states', () {
    expect(
      SystemInfoTab.bootloader(const DeviceStringsPt(), 'locked'),
      const DeviceStringsPt().locked,
    );
    expect(
      SystemInfoTab.bootloader(const DeviceStringsPt(), 'unlocked'),
      const DeviceStringsPt().unlocked,
    );
    expect(
      SystemInfoTab.bootloader(const DeviceStringsPt(), null),
      DeviceStrings.unavailable,
    );
    expect(
      SystemInfoTab.selinux(const DeviceStringsPt(), 'enforcing'),
      const DeviceStringsPt().enforcing,
    );
    expect(
      SystemInfoTab.selinux(const DeviceStringsPt(), 'permissive'),
      const DeviceStringsPt().permissive,
    );
    expect(
      SystemInfoTab.selinux(const DeviceStringsPt(), 'x'),
      DeviceStrings.unavailable,
    );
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
    expect(find.text(const DeviceStringsPt().locked), findsOneWidget);
    expect(find.text(const DeviceStringsPt().notDetected), findsOneWidget);
    expect(find.text('3 d 13 h'), findsOneWidget);
  });
}

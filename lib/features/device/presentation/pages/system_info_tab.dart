import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/system_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// Android and the state of the system.
class SystemInfoTab extends StatelessWidget {
  const SystemInfoTab({super.key});

  static String bootloader(String? v) => switch (v) {
    'locked' => DeviceStrings.locked,
    'unlocked' => DeviceStrings.unlocked,
    _ => DeviceStrings.unavailable,
  };

  static String selinux(String? v) => switch (v) {
    'enforcing' => DeviceStrings.enforcing,
    'permissive' => DeviceStrings.permissive,
    _ => DeviceStrings.unavailable,
  };

  @override
  Widget build(BuildContext context) => SectionView<SystemInfo>(
    builder: (context, s, _) {
      final uptime = s.uptime;
      return TabList([
        AppInfoRows(
          rows: [
            AppInfoRow(
              DeviceStrings.androidLabel,
              DeviceFormat.text(s.androidVersion),
            ),
            AppInfoRow(
              DeviceStrings.apiLevel,
              s.apiLevel?.toString() ?? DeviceStrings.unavailable,
            ),
            AppInfoRow(
              DeviceStrings.securityPatch,
              DeviceFormat.text(s.securityPatch),
            ),
            AppInfoRow(DeviceStrings.kernel, DeviceFormat.text(s.kernel)),
            AppInfoRow(DeviceStrings.build, DeviceFormat.text(s.buildId)),
            AppInfoRow(DeviceStrings.bootloader, bootloader(s.bootloader)),
            AppInfoRow(DeviceStrings.root, switch (s.isRooted) {
              true => DeviceStrings.detected,
              false => DeviceStrings.notDetected,
              null => DeviceStrings.unavailable,
            }),
            AppInfoRow(DeviceStrings.selinux, selinux(s.selinux)),
            AppInfoRow(
              DeviceStrings.playServices,
              DeviceFormat.text(s.playServicesVersion),
            ),
            AppInfoRow(
              DeviceStrings.webView,
              DeviceFormat.text(s.webViewVersion),
            ),
            AppInfoRow(
              DeviceStrings.uptime,
              uptime == null ? DeviceStrings.unavailable : formatUptime(uptime),
            ),
          ],
        ),
      ]);
    },
  );
}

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

  static String bootloader(DeviceStrings s, String? v) => switch (v) {
    'locked' => s.locked,
    'unlocked' => s.unlocked,
    _ => DeviceStrings.unavailable,
  };

  static String selinux(DeviceStrings s, String? v) => switch (v) {
    'enforcing' => s.enforcing,
    'permissive' => s.permissive,
    _ => DeviceStrings.unavailable,
  };

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return SectionView<SystemInfo>(
      builder: (context, info, _) {
        final uptime = info.uptime;
        return TabList([
          AppInfoRows(
            rows: [
              AppInfoRow(
                s.androidLabel,
                DeviceFormat.text(info.androidVersion),
              ),
              AppInfoRow(
                s.apiLevel,
                info.apiLevel?.toString() ?? DeviceStrings.unavailable,
              ),
              AppInfoRow(
                s.securityPatch,
                DeviceFormat.text(info.securityPatch),
              ),
              AppInfoRow(s.kernel, DeviceFormat.text(info.kernel)),
              AppInfoRow(s.build, DeviceFormat.text(info.buildId)),
              AppInfoRow(s.bootloader, bootloader(s, info.bootloader)),
              AppInfoRow(s.root, switch (info.isRooted) {
                true => s.detected,
                false => s.notDetected,
                null => DeviceStrings.unavailable,
              }),
              AppInfoRow(s.selinux, selinux(s, info.selinux)),
              AppInfoRow(
                s.playServices,
                DeviceFormat.text(info.playServicesVersion),
              ),
              AppInfoRow(s.webView, DeviceFormat.text(info.webViewVersion)),
              AppInfoRow(
                s.uptime,
                uptime == null
                    ? DeviceStrings.unavailable
                    : formatUptime(uptime),
              ),
            ],
          ),
        ]);
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_meter_list.dart';
import '../../domain/entities/cpu_info.dart';
import '../cpu_cores_naming.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';

/// Every core with its current clock against its top speed.
class CpuCoresPage extends StatelessWidget {
  const CpuCoresPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<CpuInfo>(
      title: s.cpuCores,
      onBack: onBack,
      builder: (context, cpu, history) => [
        AppMeterList(
          meters: [
            for (final core in cpu.cores)
              AppMeter(
                label: s.coreName(core.index, armCoreName(core.part)),
                reading: core.online == false
                    ? s.coreOffline
                    : DeviceFormat.frequencyKhz(core.curKhz),
                progress: core.load ?? 0,
              ),
          ],
        ),
      ],
    );
  }
}

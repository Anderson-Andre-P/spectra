import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/device_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// Model, maker and identifiers.
class DeviceTab extends StatelessWidget {
  const DeviceTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return SectionView<DeviceInfo>(
      builder: (context, d, _) => TabList([
        AppInfoRows(
          rows: [
            AppInfoRow(s.model, DeviceFormat.text(d.model)),
            AppInfoRow(s.manufacturer, DeviceFormat.text(d.manufacturerName)),
            AppInfoRow(s.codename, DeviceFormat.text(d.codename)),
            AppInfoRow(s.board, DeviceFormat.text(d.board)),
            AppInfoRow(s.hardware, DeviceFormat.text(d.hardware)),
            AppInfoRow(s.brand, DeviceFormat.text(d.brand)),
            AppInfoRow(s.buildType, DeviceFormat.text(d.buildType)),
            AppInfoRow(s.abis, DeviceFormat.list(d.abis)),
            AppInfoRow(s.androidId, DeviceFormat.text(d.androidId)),
            AppInfoRow(s.language, DeviceFormat.text(d.language)),
            AppInfoRow(s.timeZone, DeviceFormat.text(d.timeZone)),
          ],
        ),
      ]),
    );
  }
}

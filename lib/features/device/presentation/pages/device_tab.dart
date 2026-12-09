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
  Widget build(BuildContext context) => SectionView<DeviceInfo>(
    builder: (context, d, _) => TabList([
      AppInfoRows(
        rows: [
          AppInfoRow(DeviceStrings.model, DeviceFormat.text(d.model)),
          AppInfoRow(
            DeviceStrings.manufacturer,
            DeviceFormat.text(d.manufacturerName),
          ),
          AppInfoRow(DeviceStrings.codename, DeviceFormat.text(d.codename)),
          AppInfoRow(DeviceStrings.board, DeviceFormat.text(d.board)),
          AppInfoRow(DeviceStrings.hardware, DeviceFormat.text(d.hardware)),
          AppInfoRow(DeviceStrings.brand, DeviceFormat.text(d.brand)),
          AppInfoRow(DeviceStrings.buildType, DeviceFormat.text(d.buildType)),
          AppInfoRow(DeviceStrings.abis, DeviceFormat.list(d.abis)),
          AppInfoRow(DeviceStrings.androidId, DeviceFormat.text(d.androidId)),
          AppInfoRow(DeviceStrings.language, DeviceFormat.text(d.language)),
          AppInfoRow(DeviceStrings.timeZone, DeviceFormat.text(d.timeZone)),
        ],
      ),
    ]),
  );
}

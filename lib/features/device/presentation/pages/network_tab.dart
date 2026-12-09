import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../domain/entities/network_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// Wi-Fi and mobile network.
class NetworkTab extends StatelessWidget {
  const NetworkTab({super.key});

  static String signalLabel(int? level) => switch (level) {
    3 => DeviceStrings.signalExcellent,
    2 => DeviceStrings.signalGood,
    1 => DeviceStrings.signalFair,
    0 => DeviceStrings.signalPoor,
    _ => DeviceStrings.unavailable,
  };

  static String standardLabel(String? v) => switch (v) {
    'wifi4' => 'Wi-Fi 4 (802.11n)',
    'wifi5' => 'Wi-Fi 5 (802.11ac)',
    'wifi6' => 'Wi-Fi 6 (802.11ax)',
    'wifi6e' => 'Wi-Fi 6E (802.11ax)',
    'wifi7' => 'Wi-Fi 7 (802.11be)',
    'legacy' => '802.11a/b/g',
    _ => DeviceStrings.unavailable,
  };

  static String _dbm(int? v) =>
      v == null ? DeviceStrings.unavailable : '$v dBm';

  @override
  Widget build(BuildContext context) => SectionView<NetworkInfo>(
    builder: (context, n, _) {
      final wifi = n.wifi;
      final cell = n.cellular;
      final freq = wifi?.frequencyMhz;
      final channel = wifi?.channel;
      return TabList([
        const SectionOverline(DeviceStrings.wifi),
        if (wifi == null)
          const AppInfoRows(
            rows: [AppInfoRow(DeviceStrings.wifi, DeviceStrings.notConnected)],
          )
        else
          AppInfoRows(
            rows: [
              AppInfoRow(DeviceStrings.network, DeviceFormat.text(wifi.ssid)),
              AppInfoRow(
                DeviceStrings.signal,
                wifi.rssiDbm == null
                    ? DeviceStrings.unavailable
                    : '${_dbm(wifi.rssiDbm)} · ${signalLabel(wifi.signalLevel)}',
              ),
              AppInfoRow(
                DeviceStrings.linkSpeed,
                wifi.linkSpeedMbps == null
                    ? DeviceStrings.unavailable
                    : '${wifi.linkSpeedMbps} Mbps',
              ),
              AppInfoRow(
                DeviceStrings.frequency,
                freq == null
                    ? DeviceStrings.unavailable
                    : channel == null
                    ? '${formatDecimal(freq / 1000, digits: 0)} GHz'
                    : DeviceStrings.channelOf(
                        '${formatDecimal(freq / 1000, digits: 0)} GHz',
                        channel,
                      ),
              ),
              AppInfoRow(DeviceStrings.standard, standardLabel(wifi.standard)),
              AppInfoRow(
                DeviceStrings.localIp,
                DeviceFormat.text(wifi.localIp),
              ),
              AppInfoRow(DeviceStrings.dns, DeviceFormat.text(wifi.dns)),
            ],
          ),
        const SectionOverline(DeviceStrings.cellular),
        AppInfoRows(
          rows: [
            AppInfoRow(DeviceStrings.carrier, DeviceFormat.text(cell?.carrier)),
            AppInfoRow(
              DeviceStrings.technology,
              DeviceFormat.text(cell?.technology?.toUpperCase()),
            ),
            AppInfoRow(DeviceStrings.signal, _dbm(cell?.signalDbm)),
          ],
        ),
      ]);
    },
  );
}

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

  static String signalLabel(DeviceStrings s, int? level) => switch (level) {
    3 => s.signalExcellent,
    2 => s.signalGood,
    1 => s.signalFair,
    0 => s.signalPoor,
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
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return SectionView<NetworkInfo>(
      builder: (context, n, _) {
        final wifi = n.wifi;
        final cell = n.cellular;
        final freq = wifi?.frequencyMhz;
        final channel = wifi?.channel;
        return TabList([
          SectionOverline(s.wifi),
          if (wifi == null)
            AppInfoRows(rows: [AppInfoRow(s.wifi, s.notConnected)])
          else
            AppInfoRows(
              rows: [
                AppInfoRow(s.network, DeviceFormat.text(wifi.ssid)),
                AppInfoRow(
                  s.signal,
                  wifi.rssiDbm == null
                      ? DeviceStrings.unavailable
                      : '${_dbm(wifi.rssiDbm)} · ${signalLabel(s, wifi.signalLevel)}',
                ),
                AppInfoRow(
                  s.linkSpeed,
                  wifi.linkSpeedMbps == null
                      ? DeviceStrings.unavailable
                      : '${wifi.linkSpeedMbps} Mbps',
                ),
                AppInfoRow(
                  s.frequency,
                  freq == null
                      ? DeviceStrings.unavailable
                      : channel == null
                      ? '${formatDecimal(freq / 1000, digits: 0)} GHz'
                      : s.channelOf(
                          '${formatDecimal(freq / 1000, digits: 0)} GHz',
                          channel,
                        ),
                ),
                AppInfoRow(s.standard, standardLabel(wifi.standard)),
                AppInfoRow(s.localIp, DeviceFormat.text(wifi.localIp)),
                AppInfoRow(s.dns, DeviceFormat.text(wifi.dns)),
              ],
            ),
          SectionOverline(s.cellular),
          AppInfoRows(
            rows: [
              AppInfoRow(s.carrier, DeviceFormat.text(cell?.carrier)),
              AppInfoRow(
                s.technology,
                DeviceFormat.text(cell?.technology?.toUpperCase()),
              ),
              AppInfoRow(s.signal, _dbm(cell?.signalDbm)),
            ],
          ),
        ]);
      },
    );
  }
}

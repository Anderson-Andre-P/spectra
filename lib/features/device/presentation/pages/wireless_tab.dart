import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/wireless_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// Radios and ports: Bluetooth, NFC, positioning, USB and SIM.
class WirelessTab extends StatelessWidget {
  const WirelessTab({super.key});

  static String radio(bool? supported, bool? enabled) => switch (supported) {
    true => enabled == true ? DeviceStrings.enabled : DeviceStrings.supported,
    false => DeviceStrings.notSupported,
    null => DeviceStrings.unavailable,
  };

  @override
  Widget build(BuildContext context) => SectionView<WirelessInfo>(
    builder: (context, w, _) {
      final usb = [
        if (w.usbHost ?? false) DeviceStrings.usbHost,
        if (w.usbAccessory ?? false) DeviceStrings.usbAccessory,
      ];
      final slots = w.simSlots;
      return TabList([
        AppInfoRows(
          rows: [
            AppInfoRow(
              DeviceStrings.bluetooth,
              w.bluetoothVersion != null && (w.bluetoothSupported ?? false)
                  ? '${w.bluetoothVersion} · ${radio(w.bluetoothSupported, w.bluetoothEnabled)}'
                  : radio(w.bluetoothSupported, w.bluetoothEnabled),
            ),
            AppInfoRow(DeviceStrings.nfc, radio(w.nfcSupported, w.nfcEnabled)),
            AppInfoRow(DeviceStrings.uwb, DeviceFormat.supported(w.uwb)),
            AppInfoRow(DeviceStrings.gnss, DeviceFormat.list(w.gnss)),
            AppInfoRow(
              DeviceStrings.usb,
              w.usbHost == null && w.usbAccessory == null
                  ? DeviceStrings.unavailable
                  : (usb.isEmpty ? DeviceStrings.notSupported : usb.join(', ')),
            ),
            AppInfoRow(
              DeviceStrings.sim,
              slots == null
                  ? DeviceStrings.unavailable
                  : DeviceStrings.simSlots(slots, w.hasEsim ?? false),
            ),
            AppInfoRow(
              DeviceStrings.wifiDirect,
              DeviceFormat.supported(w.wifiDirect),
            ),
            AppInfoRow(
              DeviceStrings.infrared,
              DeviceFormat.supported(w.infrared),
            ),
          ],
        ),
      ]);
    },
  );
}

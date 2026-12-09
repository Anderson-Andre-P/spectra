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

  static String radio(DeviceStrings s, bool? supported, bool? enabled) =>
      switch (supported) {
        true => enabled == true ? s.enabled : s.supported,
        false => s.notSupported,
        null => DeviceStrings.unavailable,
      };

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return SectionView<WirelessInfo>(
      builder: (context, w, _) {
        final usb = [
          if (w.usbHost ?? false) s.usbHost,
          if (w.usbAccessory ?? false) s.usbAccessory,
        ];
        final slots = w.simSlots;
        return TabList([
          AppInfoRows(
            rows: [
              AppInfoRow(
                s.bluetooth,
                w.bluetoothVersion != null && (w.bluetoothSupported ?? false)
                    ? '${w.bluetoothVersion} · ${radio(s, w.bluetoothSupported, w.bluetoothEnabled)}'
                    : radio(s, w.bluetoothSupported, w.bluetoothEnabled),
              ),
              AppInfoRow(s.nfc, radio(s, w.nfcSupported, w.nfcEnabled)),
              AppInfoRow(s.uwb, DeviceFormat.supported(s, w.uwb)),
              AppInfoRow(s.gnss, DeviceFormat.list(w.gnss)),
              AppInfoRow(
                s.usb,
                w.usbHost == null && w.usbAccessory == null
                    ? DeviceStrings.unavailable
                    : (usb.isEmpty ? s.notSupported : usb.join(', ')),
              ),
              AppInfoRow(
                s.sim,
                slots == null
                    ? DeviceStrings.unavailable
                    : s.simSlots(slots, w.hasEsim ?? false),
              ),
              AppInfoRow(s.wifiDirect, DeviceFormat.supported(s, w.wifiDirect)),
              AppInfoRow(s.infrared, DeviceFormat.supported(s, w.infrared)),
            ],
          ),
        ]);
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/wireless_info.dart';
import '../device_strings.dart';
import '../system_strings.dart';
import '../widgets/radio_tile.dart';
import 'network_tab.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

/// Radios and ports: Bluetooth, Wi-Fi, positioning, NFC, USB and SIM.
class WirelessTab extends StatelessWidget {
  const WirelessTab({super.key});

  /// The pill of a radio that can be switched: on, off, no radio ("No") or
  /// unknown.
  static (String, AppTone) switchState(
    DeviceStrings s,
    SystemStrings t,
    bool? supported,
    bool? enabled,
  ) => switch ((supported, enabled)) {
    (false, _) => (s.notSupported, AppTone.neutral),
    (_, true) => (t.radioOn, AppTone.success),
    (_, false) => (t.radioOff, AppTone.neutral),
    (true, null) => (s.supported, AppTone.success),
    (null, null) => (DeviceStrings.unavailable, AppTone.neutral),
  };

  /// The pill of a capability the phone has ("Yes") or has not.
  static (String, AppTone) capability(DeviceStrings s, bool? has) =>
      switch (has) {
        true => (s.supported, AppTone.success),
        false => (s.notSupported, AppTone.neutral),
        null => (DeviceStrings.unavailable, AppTone.neutral),
      };

  /// How many radios are switched on.
  static int active(WirelessInfo w) => [
    w.bluetoothEnabled,
    w.wifiEnabled,
    w.nfcEnabled,
    w.locationEnabled,
  ].where((on) => on == true).length;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final t = SystemStrings.of(context);
    return SectionView<WirelessInfo>(
      builder: (context, w, _) {
        final usb = [
          if (w.usbHost ?? false) s.usbHost,
          if (w.usbAccessory ?? false) s.usbAccessory,
        ];
        final usbKnown = w.usbHost != null || w.usbAccessory != null;
        final slots = w.simSlots;
        final bt = switchState(s, t, w.bluetoothSupported, w.bluetoothEnabled);
        final wifi = switchState(s, t, w.wifiSupported, w.wifiEnabled);
        final nfc = switchState(s, t, w.nfcSupported, w.nfcEnabled);
        final gps = w.gnss.isEmpty
            ? (DeviceStrings.unavailable, AppTone.neutral)
            : switchState(s, t, true, w.locationEnabled);
        final usbState = !usbKnown
            ? (DeviceStrings.unavailable, AppTone.neutral)
            : capability(s, usb.isNotEmpty);
        final tiles = [
          RadioTile(
            name: s.bluetooth,
            icon: Icons.bluetooth,
            state: bt.$1,
            tone: bt.$2,
            detail: w.bluetoothSupported == true
                ? [
                    ?w.bluetoothVersion,
                    if (w.bluetoothLeAudio ?? false) t.leAudio,
                  ].join(' · ')
                : null,
            accent: AppAccent.blue,
          ),
          RadioTile(
            name: s.wifi,
            icon: Icons.wifi,
            state: wifi.$1,
            tone: wifi.$2,
            detail: w.wifiMaxStandard == null
                ? null
                : NetworkTab.standardLabel(w.wifiMaxStandard),
            accent: AppAccent.sky,
          ),
          RadioTile(
            name: t.gps,
            icon: Icons.gps_fixed,
            state: gps.$1,
            tone: gps.$2,
            detail: w.gnss.isEmpty ? null : w.gnss.join(' + '),
            accent: AppAccent.emerald,
          ),
          RadioTile(
            name: s.nfc,
            icon: Icons.nfc,
            state: nfc.$1,
            tone: nfc.$2,
            detail: w.nfcSupported == true
                ? t.nfcDetail(w.nfcHce ?? false)
                : null,
            accent: AppAccent.violet,
          ),
          RadioTile(
            name: s.uwb,
            icon: Icons.sensors,
            state: capability(s, w.uwb).$1,
            tone: capability(s, w.uwb).$2,
            detail: t.uwbName,
            accent: AppAccent.indigo,
          ),
          RadioTile(
            name: s.sim,
            icon: Icons.sim_card,
            state: slots == null
                ? DeviceStrings.unavailable
                : t.simCount(slots),
            tone: slots == null || slots == 0
                ? AppTone.neutral
                : AppTone.success,
            detail: slots == null
                ? null
                : s.simSlots(slots, w.hasEsim ?? false),
            accent: AppAccent.amber,
          ),
          RadioTile(
            name: s.usb,
            icon: Icons.usb,
            state: usbState.$1,
            tone: usbState.$2,
            detail: usb.isEmpty ? null : usb.join(', '),
            accent: AppAccent.slate,
          ),
          RadioTile(
            name: s.infrared,
            icon: Icons.settings_remote,
            state: capability(s, w.infrared).$1,
            tone: capability(s, w.infrared).$2,
            accent: AppAccent.orange,
          ),
          RadioTile(
            name: s.wifiDirect,
            icon: Icons.wifi_tethering,
            state: capability(s, w.wifiDirect).$1,
            tone: capability(s, w.wifiDirect).$2,
            accent: AppAccent.green,
          ),
        ];
        return TabList([
          AppHeroCard(
            overline: t.radios,
            value: '${active(w)}',
            unit: t.radiosActive,
            detail: t.radiosDetail,
            tone: AppHeroTone.violet,
          ),
          for (var i = 0; i < tiles.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[i]),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: i + 1 < tiles.length
                        ? tiles[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ]);
      },
    );
  }
}

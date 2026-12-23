import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/wireless_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/core/widgets/app_tone.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/system_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/wireless_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words a switchable radio and a capability', () {
    const s = DeviceStringsPt();
    const t = SystemStringsPt();
    expect(WirelessTab.switchState(s, t, true, true), (
      t.radioOn,
      AppTone.success,
    ));
    expect(WirelessTab.switchState(s, t, true, false), (
      t.radioOff,
      AppTone.neutral,
    ));
    expect(WirelessTab.switchState(s, t, false, null), (
      s.notSupported,
      AppTone.neutral,
    ));
    expect(WirelessTab.switchState(s, t, null, null), (
      DeviceStrings.unavailable,
      AppTone.neutral,
    ));
    expect(WirelessTab.capability(s, true), (s.supported, AppTone.success));
    expect(WirelessTab.capability(s, null).$1, DeviceStrings.unavailable);
  });

  test('counts the radios that are switched on', () {
    expect(
      WirelessTab.active(
        const WirelessInfo(
          bluetoothEnabled: true,
          wifiEnabled: true,
          nfcEnabled: false,
          locationEnabled: null,
        ),
      ),
      2,
    );
  });

  testBothThemes('shows radios, positioning, USB and SIM', (
    tester,
    dark,
  ) async {
    await pumpSection<WirelessInfo>(
      tester,
      const WirelessInfo(
        bluetoothSupported: true,
        bluetoothEnabled: true,
        bluetoothVersion: '5.0',
        nfcSupported: true,
        nfcEnabled: false,
        uwb: true,
        wifiDirect: true,
        infrared: false,
        usbHost: true,
        simSlots: 1,
        hasEsim: true,
        wifiSupported: true,
        wifiEnabled: true,
        locationEnabled: true,
        gnss: ['GPS'],
      ),
      const Scaffold(body: WirelessTab()),
      dark: dark,
    );
    const pt = DeviceStringsPt();
    const sys = SystemStringsPt();
    expect(find.text('5.0'), findsOneWidget);
    expect(find.text(sys.radioOn), findsNWidgets(3)); // Bluetooth, Wi-Fi, GPS
    expect(find.text(sys.radioOff), findsOneWidget); // NFC
    expect(find.text('GPS'), findsNWidgets(2));
    expect(find.text(pt.usbHost), findsOneWidget);
    expect(find.text('1 chip + eSIM'), findsOneWidget);
    expect(find.text(sys.simCount(1)), findsOneWidget);
    expect(find.text(pt.notSupported), findsOneWidget); // infrared
    expect(find.text('3'), findsOneWidget); // radios on: BT, Wi-Fi, GPS
  });

  testBothThemes('a phone that reports nothing shows dashes', (
    tester,
    dark,
  ) async {
    await pumpSection<WirelessInfo>(
      tester,
      const WirelessInfo(),
      const Scaffold(body: WirelessTab()),
      dark: dark,
    );
    expect(find.text(DeviceStrings.unavailable), findsWidgets);
  });

  testBothThemes('shows what each radio can do', (tester, dark) async {
    await pumpSection<WirelessInfo>(
      tester,
      const WirelessInfo(
        bluetoothSupported: true,
        bluetoothVersion: '5.3',
        bluetoothLeAudio: true,
        nfcSupported: true,
        nfcHce: true,
        wifiSupported: true,
        wifiMaxStandard: 'wifi6e',
      ),
      const Scaffold(body: WirelessTab()),
      dark: dark,
    );
    expect(find.text('5.3 · LE Audio'), findsOneWidget);
    expect(find.text('Leitor · HCE'), findsOneWidget);
    expect(find.text('Wi-Fi 6E (802.11ax)'), findsOneWidget);
  });
}

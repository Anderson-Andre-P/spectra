import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/wireless_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/wireless_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words a radio as enabled, supported or not', () {
    expect(
      WirelessTab.radio(const DeviceStringsPt(), true, true),
      const DeviceStringsPt().enabled,
    );
    expect(
      WirelessTab.radio(const DeviceStringsPt(), true, false),
      const DeviceStringsPt().supported,
    );
    expect(
      WirelessTab.radio(const DeviceStringsPt(), false, null),
      const DeviceStringsPt().notSupported,
    );
    expect(
      WirelessTab.radio(const DeviceStringsPt(), null, null),
      DeviceStrings.unavailable,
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
        gnss: ['GPS'],
      ),
      const Scaffold(body: WirelessTab()),
      dark: dark,
    );
    expect(
      find.text('5.0 · ${const DeviceStringsPt().enabled}'),
      findsOneWidget,
    );
    expect(find.text(const DeviceStringsPt().supported), findsNWidgets(3));
    expect(find.text('GPS'), findsOneWidget);
    expect(find.text(const DeviceStringsPt().usbHost), findsOneWidget);
    expect(find.text('1 chip + eSIM'), findsOneWidget);
    expect(find.text(const DeviceStringsPt().notSupported), findsOneWidget);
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
}

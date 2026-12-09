import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/network_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/network_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words the signal and the wifi standard', () {
    expect(
      NetworkTab.signalLabel(const DeviceStringsPt(), 3),
      const DeviceStringsPt().signalExcellent,
    );
    expect(
      NetworkTab.signalLabel(const DeviceStringsPt(), 0),
      const DeviceStringsPt().signalPoor,
    );
    expect(
      NetworkTab.signalLabel(const DeviceStringsPt(), null),
      DeviceStrings.unavailable,
    );
    expect(NetworkTab.standardLabel('wifi7'), 'Wi-Fi 7 (802.11be)');
    expect(NetworkTab.standardLabel('x'), DeviceStrings.unavailable);
  });

  testBothThemes('shows the wifi link and the mobile network', (
    tester,
    dark,
  ) async {
    await pumpSection<NetworkInfo>(
      tester,
      const NetworkInfo(
        isOnline: true,
        wifi: WifiLink(
          ssid: 'Home 5G',
          rssiDbm: -52,
          linkSpeedMbps: 866,
          frequencyMhz: 5180,
          channel: 36,
          standard: 'wifi7',
          localIp: '192.168.0.24',
        ),
        cellular: CellularLink(carrier: 'T-Mobile', technology: '5g'),
      ),
      const Scaffold(body: NetworkTab()),
      dark: dark,
    );
    expect(find.text('Home 5G'), findsOneWidget);
    expect(find.text('-52 dBm · Excelente'), findsOneWidget);
    expect(find.text('866 Mbps'), findsOneWidget);
    expect(find.text('5 GHz · canal 36'), findsOneWidget);
    expect(find.text('192.168.0.24'), findsOneWidget);
    expect(find.text('T-Mobile'), findsOneWidget);
    expect(find.text('5G'), findsOneWidget);
  });

  testBothThemes('says so when there is no wifi', (tester, dark) async {
    await pumpSection<NetworkInfo>(
      tester,
      const NetworkInfo(isOnline: false),
      const Scaffold(body: NetworkTab()),
      dark: dark,
    );
    expect(find.text(const DeviceStringsPt().notConnected), findsOneWidget);
  });
}

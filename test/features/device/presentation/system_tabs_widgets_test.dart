import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_chip.dart';
import 'package:spectra/core/widgets/app_info_rows.dart';
import 'package:spectra/core/widgets/app_signal_bars.dart';
import 'package:spectra/features/device/presentation/system_format.dart';
import 'package:spectra/features/device/presentation/system_strings.dart';
import 'package:spectra/features/device/presentation/system_strings_en.dart';
import 'package:spectra/features/device/presentation/system_strings_es.dart';
import 'package:spectra/features/device/presentation/system_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/device_phone_card.dart';
import 'package:spectra/features/device/presentation/widgets/kv_card.dart';
import 'package:spectra/features/device/presentation/widgets/radio_tile.dart';
import 'package:spectra/features/device/presentation/widgets/wifi_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  test('every language words the same members', () {
    for (final s in <SystemStrings>[
      const SystemStringsEn(),
      const SystemStringsEs(),
      const SystemStringsPt(),
    ]) {
      expect(s.monthsShort, hasLength(12));
      expect(s.apiLine(35, 'X'), contains('35'));
      expect(s.signalDbm(-80), contains('-80'));
      expect(s.simCount(2), contains('2'));
      expect(s.securityTitle, isNotEmpty);
      expect(s.largestApps, isNotEmpty);
      expect(s.radiosDetail, isNotEmpty);
    }
    expect(
      const SystemStringsPt().radioOn,
      isNot(const SystemStringsEn().radioOn),
    );
  });

  test('formats the patch, the ids and the signal', () {
    const pt = SystemStringsPt();
    expect(SystemFormat.patch(pt, '2025-11-05'), 'nov 2025');
    expect(SystemFormat.patch(pt, 'garbage'), 'garbage');
    expect(SystemFormat.patch(pt, null), '—');
    expect(SystemFormat.masked('abcdef1234'), '•••• 1234');
    expect(SystemFormat.masked(null), '—');
    expect(SystemFormat.androidName(35), 'Vanilla Ice Cream');
    expect(SystemFormat.androidName(28), isNull);
    expect(SystemFormat.signalShare(-120), 0);
    expect(SystemFormat.signalShare(-30), 1);
  });

  testBothThemes('KvCard shows its title, rows and an action', (
    tester,
    dark,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      KvCard(
        title: 'Addresses',
        rows: [
          const AppInfoRow('IP', '10.0.0.2'),
          AppInfoRow('Name', '—', action: ('Allow', () => taps++)),
        ],
      ),
      dark: dark,
    );
    expect(find.text('ADDRESSES'), findsOneWidget);
    expect(find.text('10.0.0.2'), findsOneWidget);
    await tester.tap(find.text('Allow'));
    expect(taps, 1);
  });

  testBothThemes('DevicePhoneCard shows the model, maker and chips', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const DevicePhoneCard(
        overline: 'Your device',
        name: 'Pixel',
        subtitle: 'Google · husky',
        chips: ['Tensor G3'],
      ),
      dark: dark,
    );
    expect(find.text('Pixel'), findsOneWidget);
    expect(find.text('Tensor G3'), findsOneWidget);
    expect(find.byKey(DevicePhoneCard.frameKey), findsOneWidget);
  });

  testBothThemes('RadioTile shows name, state and detail', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const RadioTile(
        name: 'NFC',
        icon: Icons.nfc,
        state: 'On',
        detail: 'Reader',
      ),
      dark: dark,
    );
    expect(find.text('NFC'), findsOneWidget);
    expect(find.text('On'), findsOneWidget);
    expect(find.text('Reader'), findsOneWidget);
    expect(find.byKey(RadioTile.iconKey), findsOneWidget);
  });

  testBothThemes('WifiCard plots only from two readings on', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const WifiCard(title: 'Wi-Fi', name: 'Home', level: 2, history: [-50]),
      dark: dark,
    );
    expect(find.byKey(WifiCard.chartKey), findsNothing);
    await pumpApp(
      tester,
      const WifiCard(
        title: 'Wi-Fi',
        name: 'Home',
        level: 2,
        history: [-50, -52, -49],
      ),
      dark: dark,
    );
    expect(find.byKey(WifiCard.chartKey), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testBothThemes('the widgets hold at text scale 1.3 without overflow', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: SizedBox(
          width: 360,
          child: ListView(
            children: const [
              WifiCard(
                title: 'Wi-Fi',
                name: 'Home-5G with a rather long name',
                quality: 'Channel 36 · Excellent',
                level: 3,
                history: [-50, -52, -49],
                chips: [
                  AppChip(label: '5 GHz'),
                  AppChip(label: '866 Mbps'),
                ],
              ),
              DevicePhoneCard(
                overline: 'Your device',
                name: 'Pixel 8 Pro',
                subtitle: 'Google · husky',
                chips: ['Tensor G3', '12 GB'],
              ),
              Row(
                children: [
                  Expanded(
                    child: RadioTile(
                      name: 'Wi-Fi Direct',
                      icon: Icons.wifi_tethering,
                      state: 'Not supported',
                      detail: 'Wi-Fi 6E (802.11ax)',
                    ),
                  ),
                  Expanded(
                    child: RadioTile(
                      name: 'NFC',
                      icon: Icons.nfc,
                      state: 'On',
                      detail: 'Reader',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      dark: dark,
    );
    expect(tester.takeException(), isNull);
  });

  testBothThemes('signal bars and radio tiles speak', (tester, dark) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const Column(
        children: [
          AppSignalBars(level: 3, semanticLabel: 'Signal Excellent'),
          RadioTile(
            name: 'NFC',
            icon: Icons.nfc,
            state: 'On',
            detail: 'Reader',
          ),
        ],
      ),
      dark: dark,
    );
    expect(find.bySemanticsLabel('Signal Excellent'), findsOneWidget);
    expect(find.bySemanticsLabel('NFC, On, Reader'), findsOneWidget);
    handle.dispose();
  });
}

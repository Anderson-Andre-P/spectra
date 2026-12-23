import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/device_info.dart';
import 'package:spectra/features/device/presentation/pages/device_tab.dart';
import 'package:spectra/features/device/presentation/widgets/device_phone_card.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  testBothThemes('shows the model, maker and identifiers', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceInfo>(
      tester,
      const DeviceInfo(
        model: 'Pixel 8 Pro',
        manufacturer: 'google',
        codename: 'husky',
        abis: ['arm64-v8a', 'armeabi-v7a'],
        language: 'pt-BR',
        androidId: 'a1b2c3d4e5f63f2a',
        fingerprint: 'google/husky/husky:15/AP3A:user/release-keys',
        socModel: 'Tensor G3',
        ramBytes: 11200000000,
        screenWidthPx: 1344,
        screenHeightPx: 2992,
        densityDpi: 489,
      ),
      const Scaffold(body: DeviceTab()),
      dark: dark,
    );
    expect(find.text('Pixel 8 Pro'), findsNWidgets(2)); // card and row
    expect(find.text('Google · husky'), findsOneWidget);
    expect(find.text('Tensor G3'), findsOneWidget);
    expect(find.text('12 GB'), findsOneWidget);
    expect(find.text('•••• 3f2a'), findsOneWidget);
    expect(find.text('a1b2c3d4e5f63f2a'), findsNothing);
    expect(find.text('1344 × 2992', skipOffstage: false), findsOneWidget);
    expect(find.text('489 dpi', skipOffstage: false), findsOneWidget);
    expect(find.byKey(DevicePhoneCard.frameKey), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('husky'), findsOneWidget);
    expect(
      find.text('arm64-v8a, armeabi-v7a', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('pt-BR', skipOffstage: false), findsOneWidget);
  });

  testBothThemes('without fingerprint or ids it shows dashes, no fingerprint', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceInfo>(
      tester,
      const DeviceInfo(),
      const Scaffold(body: DeviceTab()),
      dark: dark,
    );
    expect(find.text('—'), findsWidgets);
    expect(find.text('IMPRESSÃO DIGITAL DO BUILD'), findsNothing);
  });
}

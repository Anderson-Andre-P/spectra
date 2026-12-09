import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/device_info.dart';
import 'package:spectra/features/device/presentation/pages/device_tab.dart';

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
      ),
      const Scaffold(body: DeviceTab()),
      dark: dark,
    );
    expect(find.text('Pixel 8 Pro'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('husky'), findsOneWidget);
    expect(find.text('arm64-v8a, armeabi-v7a'), findsOneWidget);
    expect(find.text('pt-BR'), findsOneWidget);
  });
}

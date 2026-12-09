import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/constants/strings/common_strings.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/features/home/presentation/home_strings.dart';
import 'package:spectra/features/splash/presentation/splash_strings.dart';

import '../../helpers/pump_app.dart';

void main() {
  const cases = [
    (
      locale: Locale('pt', 'BR'),
      back: 'Voltar',
      unexpected: 'Algo deu errado. Tente de novo.',
      unavailable: 'Este dado não está disponível neste aparelho.',
      tabs: ['Dashboard', 'Hardware', 'Sensores', 'Sistema'],
      tagline: 'Seu aparelho, por dentro',
    ),
    (
      locale: Locale('en', 'US'),
      back: 'Back',
      unexpected: 'Something went wrong. Try again.',
      unavailable: 'This reading is not available on this phone.',
      tabs: ['Dashboard', 'Hardware', 'Sensors', 'System'],
      tagline: 'Your phone, inside out',
    ),
    (
      locale: Locale('es'),
      back: 'Volver',
      unexpected: 'Algo salió mal. Inténtalo de nuevo.',
      unavailable: 'Este dato no está disponible en este teléfono.',
      tabs: ['Panel', 'Hardware', 'Sensores', 'Sistema'],
      tagline: 'Tu teléfono, por dentro',
    ),
  ];

  for (final want in cases) {
    testWidgets('speaks ${want.locale}', (tester) async {
      late CommonStrings common;
      late HomeStrings home;
      late SplashStrings splash;
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            common = CommonStrings.of(context);
            home = HomeStrings.of(context);
            splash = SplashStrings.of(context);
            return const SizedBox.shrink();
          },
        ),
        locale: want.locale,
      );
      expect(common.back, want.back);
      expect(common.failure(const UnexpectedFailure()), want.unexpected);
      expect(common.failure(const UnavailableFailure()), want.unavailable);
      expect(common.errorCode('E1'), contains('E1'));
      expect([
        home.tabDashboard,
        home.tabHardware,
        home.tabSensors,
        home.tabSystem,
      ], want.tabs);
      expect(splash.tagline, want.tagline);
      expect(SplashStrings.name, 'Spectra');
    });
  }
}

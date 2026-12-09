import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/l10n/app_language.dart';

void main() {
  test('resolves a locale to a supported language', () {
    expect(AppLanguage.fromLocale(const Locale('pt', 'PT')), AppLanguage.ptBr);
    expect(AppLanguage.fromLocale(const Locale('es', 'MX')), AppLanguage.es);
    expect(AppLanguage.fromLocale(const Locale('fr')), AppLanguage.enUs);
    expect(AppLanguage.fromLocale(null), AppLanguage.enUs);
  });

  test('exposes locale, intl name and supported locales', () {
    expect(AppLanguage.ptBr.locale, const Locale('pt', 'BR'));
    expect(AppLanguage.enUs.locale, const Locale('en', 'US'));
    expect(AppLanguage.es.locale, const Locale('es'));
    expect(AppLanguage.ptBr.intlName, 'pt_BR');
    expect(AppLanguage.enUs.intlName, 'en_US');
    expect(AppLanguage.es.intlName, 'es');
    expect(AppLanguage.supportedLocales, [
      const Locale('pt', 'BR'),
      const Locale('en', 'US'),
      const Locale('es'),
    ]);
  });

  testWidgets('of reads the locale from the context', (tester) async {
    late AppLanguage seen;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('es', 'AR'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Builder(
          builder: (context) {
            seen = AppLanguage.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, AppLanguage.es);
  });
}

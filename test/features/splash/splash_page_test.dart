import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/splash/presentation/pages/splash_page.dart';
import 'package:spectra/features/splash/presentation/splash_strings.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows the brand and calls onDone after the hold', (
    tester,
    dark,
  ) async {
    var done = 0;
    await pumpApp(tester, SplashPage(onDone: () => done++), dark: dark);
    expect(find.text(SplashStrings.name), findsOneWidget);
    expect(done, 0);

    await tester.pump(const Duration(seconds: 2));
    expect(done, 1);
  });
}

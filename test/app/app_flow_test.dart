import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/app/app.dart';
import 'package:spectra/app/navigation/app_router.dart';
import 'package:spectra/core/di/injection_container.dart';
import 'package:spectra/features/home/presentation/pages/home_page.dart';
import 'package:spectra/features/splash/presentation/pages/splash_page.dart';

import '../helpers/phone_screen.dart';

void main() {
  tearDown(() => sl.reset());

  testWidgets('opens on the splash, then lands on home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await setupDependencies();
    usePhoneScreen(tester);
    await tester.pumpWidget(App(router: AppRouter.create()));
    expect(find.byType(SplashPage), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });
}

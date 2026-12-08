import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/home/presentation/home_strings.dart';
import 'package:spectra/features/home/presentation/pages/home_page.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows the title and the placeholder', (tester, dark) async {
    await pumpApp(tester, const HomePage(), dark: dark);
    expect(find.text(HomeStrings.title), findsOneWidget);
    expect(find.text(HomeStrings.emptyTitle), findsOneWidget);
  });
}

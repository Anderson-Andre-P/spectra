import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_chip.dart';
import 'package:spectra/features/device/presentation/widgets/lens_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testBothThemes('a lens card shows its badge, detail and chips', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const LensCard(
        name: 'Principal',
        megapixels: '50',
        megapixelsUnit: 'MP',
        accent: AppAccent.blue,
        detail: 'f/1,68',
        chips: ['OIS', 'Flash'],
      ),
      dark: dark,
    );
    expect(find.byKey(LensCard.badgeKey), findsOneWidget);
    expect(find.text('Principal'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('MP'), findsOneWidget);
    expect(find.text('f/1,68'), findsOneWidget);
    expect(find.byType(AppChip), findsNWidgets(2));
  });

  testBothThemes('a lens card without detail or chips stays plain', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const LensCard(
        name: 'Frontal',
        megapixels: '—',
        megapixelsUnit: 'MP',
        accent: AppAccent.amber,
      ),
      dark: dark,
    );
    expect(find.byType(AppChip), findsNothing);
    expect(find.text('—'), findsOneWidget);
  });
}

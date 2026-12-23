import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/presentation/system_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/uptime_week_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 12, 23, 12);

  double fill(WidgetTester tester, int i) => tester
      .widget<FractionallySizedBox>(find.byKey(UptimeWeekCard.barKey(i)))
      .heightFactor!;

  testBothThemes('draws the days since boot and leaves earlier ones empty', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      UptimeWeekCard(uptime: const Duration(days: 1, hours: 12), now: now),
      dark: dark,
    );
    expect(find.text('1 d 12 h'), findsOneWidget);
    expect(find.text(const SystemStringsPt().uptimeCaption), findsOneWidget);
    expect(fill(tester, 4), 0);
    expect(fill(tester, 5), closeTo(1, 1e-9));
    expect(fill(tester, 6), closeTo(12 / 24, 1e-9));
    // 2026-12-23 is a Wednesday: the last initial is Q (quarta).
    expect(find.text('Q'), findsWidgets);
  });

  testBothThemes('an unknown uptime shows a dash and empty bars', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, UptimeWeekCard(uptime: null, now: now), dark: dark);
    expect(find.text('—'), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      expect(fill(tester, i), 0);
    }
  });

  testWidgets('holds at text scale 1.3', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      UptimeWeekCard(uptime: const Duration(days: 3, hours: 14), now: now),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('3 d 14 h'), findsOneWidget);
  });
}

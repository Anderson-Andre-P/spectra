import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_area_chart_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows the title in caps, the value and one line', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppAreaChartCard(
        title: 'Uso da CPU · 60 s',
        valueLabel: '38%',
        values: [10, 40, 25, 38],
        minY: 0,
        maxY: 100,
      ),
      dark: dark,
    );
    expect(find.text('USO DA CPU · 60 S'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData.single.spots, hasLength(4));
  });

  testBothThemes('draws with a single sample', (tester, dark) async {
    await pumpApp(
      tester,
      const AppAreaChartCard(title: 'GPU', valueLabel: '1%', values: [1]),
      dark: dark,
    );
    expect(tester.takeException(), isNull);
  });
}

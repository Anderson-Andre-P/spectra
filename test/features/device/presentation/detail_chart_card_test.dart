import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';
import 'package:spectra/features/device/presentation/widgets/detail_chart_card.dart';

import '../../../helpers/plot_card.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testBothThemes('without a reading it collects data and keeps the window', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const DetailChartCard(
        title: 'Uso da GPU',
        current: null,
        unit: '%',
        history: [],
        window: DetailChartWindow.minute,
      ),
      dark: dark,
    );
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, 'Uso da GPU · 60 s');
    expect(chart.notice, 'Coletando dados…');
    expect(find.text('últimos 60 s'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
    expect(plotLines(tester, find.byType(AppPlotCard)), isEmpty);
  });

  testBothThemes('min and max come from the history', (tester, dark) async {
    await pumpApp(
      tester,
      const DetailChartCard(
        title: 'Temperatura da CPU',
        current: 41,
        unit: '°C',
        history: [36, 38.4, 42, 41],
        window: DetailChartWindow.tenMinutes,
      ),
      dark: dark,
    );
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(
      find.text('mín. 36 °C · máx. 42 °C · últimos 10 min'),
      findsOneWidget,
    );
    expect(chart.notice, isNull);
    expect(chart.fill, isTrue);
    // A warm reading no longer recolours the chart: the primary blue.
    final c = dark ? AppColors.dark : AppColors.light;
    expect(plotLines(tester, find.byType(AppPlotCard)), [c.primary]);
    expect(plotFilled(tester, find.byType(AppPlotCard)), isTrue);
  });

  testBothThemes('a notice from the caller replaces the plot and is what a '
      'screen reader hears with the title', (tester, dark) async {
    await pumpApp(
      tester,
      const DetailChartCard(
        title: 'Uso da CPU',
        current: null,
        unit: '%',
        history: [],
        window: DetailChartWindow.minute,
        unavailableLabel: 'Indisponível neste aparelho',
      ),
      dark: dark,
    );
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.notice, 'Indisponível neste aparelho');
    expect(chart.semanticLabel, 'Uso da CPU, Indisponível neste aparelho');
  });

  testBothThemes('an accent colours the line', (tester, dark) async {
    await pumpApp(
      tester,
      const DetailChartCard(
        title: 'Uso da GPU',
        current: 24,
        unit: '%',
        history: [10, 20, 24],
        window: DetailChartWindow.minute,
        accent: AppAccent.sky,
      ),
      dark: dark,
    );
    final c = dark ? AppColors.dark : AppColors.light;
    expect(plotLines(tester, find.byType(AppPlotCard)), [
      c.accent(AppAccent.sky),
    ]);
  });
}

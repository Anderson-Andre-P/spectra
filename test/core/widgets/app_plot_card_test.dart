import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';

import '../../helpers/plot_card.dart';
import '../../helpers/pump_app.dart';

Widget _card({
  List<AppChartSeries>? series,
  bool fill = false,
  String? notice,
  Widget? trailing,
  Widget? header,
  Widget? footer,
  String? start,
  String? end,
  VoidCallback? onTap,
}) => SizedBox(
  width: 340,
  child: AppPlotCard(
    title: 'Load · 60 s',
    series:
        series ??
        const [
          AppChartSeries(points: [10, 30, 20, 40]),
        ],
    semanticLabel: 'Load',
    fill: fill,
    notice: notice,
    trailing: trailing,
    header: header,
    footer: footer,
    startLabel: start,
    endLabel: end,
    onTap: onTap,
  ),
);

void main() {
  testBothThemes('the title in caps, the trailing, the header and the '
      'footer around the plot', (tester, dark) async {
    await pumpApp(
      tester,
      _card(
        trailing: const Text('%'),
        header: const Text('header'),
        footer: const Text('footer'),
      ),
      dark: dark,
    );
    expect(find.text('LOAD · 60 S'), findsOneWidget);
    for (final t in ['%', 'header', 'footer']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    final y = [
      for (final t in ['LOAD · 60 S', 'header'])
        tester.getTopLeft(find.text(t)).dy,
      tester.getTopLeft(find.byKey(AppPlotCard.plotKey)).dy,
      tester.getTopLeft(find.text('footer')).dy,
    ];
    expect(y, orderedEquals([...y]..sort()));
  });

  testBothThemes('draws a line of the primary blue and a filled area on '
      'demand', (tester, dark) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _card(fill: true), dark: dark);
    expect(plotLines(tester, find.byType(AppPlotCard)), [c.primary]);
    expect(plotFilled(tester, find.byType(AppPlotCard)), isTrue);
    expect(find.byKey(AppPlotCard.gridKey), findsOneWidget);

    await pumpApp(tester, _card(), dark: dark);
    expect(plotFilled(tester, find.byType(AppPlotCard)), isFalse);
  });

  testBothThemes('an accent colours its line, several series make several '
      'lines, a gap breaks a line', (tester, dark) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(
      tester,
      _card(
        series: const [
          AppChartSeries(points: [10, null, 30], accent: AppAccent.violet),
          AppChartSeries(points: [5, 6, 7], accent: AppAccent.green),
        ],
      ),
      dark: dark,
    );
    expect(plotLines(tester, find.byType(AppPlotCard)), [
      c.accent(AppAccent.violet),
      c.accent(AppAccent.green),
    ]);
    final lines = tester.widget<LineChart>(find.byKey(AppPlotCard.linesKey));
    // The first series is two runs of one reading, the second one run.
    expect(lines.data.lineBarsData, hasLength(3));
  });

  testBothThemes('a notice replaces the lines and leaves the middle of the '
      'plot free', (tester, dark) async {
    await pumpApp(tester, _card(notice: 'Collecting data…'), dark: dark);
    expect(find.byKey(AppPlotCard.noticeKey), findsOneWidget);
    expect(find.text('Collecting data…'), findsOneWidget);
    expect(find.byKey(AppPlotCard.linesKey), findsNothing);
    expect(plotLines(tester, find.byType(AppPlotCard)), isEmpty);
  });

  testBothThemes('the time axis shows when an end is given', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      _card(start: '−60 s', end: 'now'),
      dark: dark,
    );
    expect(find.text('−60 s'), findsOneWidget);
    expect(find.text('now'), findsOneWidget);
  });

  testWidgets('a tap opens it and a screen reader hears the label only', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpApp(tester, _card(onTap: () => taps++));
    await tester.tap(find.byType(AppPlotCard));
    expect(taps, 1);
    expect(find.bySemanticsLabel('Load'), findsOneWidget);
    expect(find.bySemanticsLabel('LOAD · 60 S'), findsNothing);
    handle.dispose();
  });
}

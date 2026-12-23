import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';

import '../../helpers/pump_app.dart';

// Widths of the "Cartão de gráfico" variants on the 390-wide frames.
const _halfWidth = 165.0;
const _fullWidth = 342.0;

AppChartCard _card({
  AppChartSize size = AppChartSize.half,
  List<AppChartSeries> series = const [
    AppChartSeries(points: [19, 30, 51, 37]),
  ],
  String? collectingLabel,
  VoidCallback? onTap,
  String? startLabel = '−5 min',
  String? endLabel = 'agora',
}) => AppChartCard(
  title: 'CPU',
  icon: Icons.memory,
  value: '37',
  unit: '%',
  caption: 'mín. 19 % · máx. 51 %',
  series: series,
  semanticLabel: 'CPU, 37 %, mínimo 19 %, máximo 51 %',
  size: size,
  collectingLabel: collectingLabel,
  minY: 0,
  maxY: 100,
  onTap: onTap,
  startLabel: startLabel,
  endLabel: endLabel,
);

Future<void> _pump(
  WidgetTester tester,
  AppChartCard card, {
  bool dark = false,
  double width = _halfWidth,
}) => pumpApp(
  tester,
  SizedBox(width: width, child: card),
  dark: dark,
);

LineChartData _lines(WidgetTester tester) =>
    tester.widget<LineChart>(find.byKey(AppChartCard.linesKey)).data;

LineChartData _area(WidgetTester tester) =>
    tester.widget<LineChart>(find.byKey(AppChartCard.areaKey)).data;

List<LineChartBarData> _bars(WidgetTester tester) =>
    _lines(tester).lineBarsData;

void main() {
  for (final size in AppChartSize.values) {
    testBothThemes('the ${size.name} card shows header, value and plot', (
      tester,
      dark,
    ) async {
      final c = dark ? AppColors.dark : AppColors.light;
      await _pump(
        tester,
        _card(size: size),
        dark: dark,
        width: size == AppChartSize.half ? _halfWidth : _fullWidth,
      );
      expect(find.text('CPU'), findsOneWidget);
      expect(find.text('37'), findsOneWidget);
      expect(find.text('%'), findsOneWidget);
      expect(find.text('mín. 19 % · máx. 51 %'), findsOneWidget);
      expect(find.text('−5 min'), findsOneWidget);
      expect(find.text('agora'), findsOneWidget);
      final badge = tester.widget<AppIconBox>(find.byType(AppIconBox));
      expect(badge.solid, isTrue);
      expect(badge.tone, AppTone.primary);
      expect(tester.getSize(find.byType(AppIconBox)).width, AppSizes.statBadge);
      final glyph = tester.widget<Icon>(find.byIcon(Icons.memory));
      expect(glyph.color, c.onPrimary);
      expect(glyph.size, AppSizes.statBadgeIcon);
      final bar = _bars(tester).single;
      expect(bar.color, c.primary);
      expect(bar.barWidth, AppSizes.chartLine);
      expect(bar.belowBarData.show, isFalse);
      final area = _area(tester).lineBarsData.single;
      expect(area.belowBarData.show, isTrue);
      expect(area.belowBarData.color, c.primarySubtle);
      expect(area.barWidth, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the full card fills the width it is given', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          SizedBox(
            width: _fullWidth,
            child: _card(size: AppChartSize.full),
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byType(AppChartCard)).width, _fullWidth);
  });

  testWidgets('a gap breaks the line into separate segments', (tester) async {
    await _pump(
      tester,
      _card(
        series: const [
          AppChartSeries(points: [10, 20, null, null, 40, 50, 60]),
        ],
      ),
    );
    final bars = _bars(tester);
    expect(bars, hasLength(2));
    expect(bars[0].spots, const [FlSpot(0, 10), FlSpot(1, 20)]);
    expect(bars[1].spots, const [FlSpot(4, 40), FlSpot(5, 50), FlSpot(6, 60)]);
  });

  testWidgets('the axis spans every slot, gaps included', (tester) async {
    await _pump(
      tester,
      _card(
        series: const [
          AppChartSeries(points: [null, null, 5, 6]),
        ],
      ),
    );
    final data = _lines(tester);
    expect(data.minX, 0);
    expect(data.maxX, 3);
    expect(data.minY, 0);
    expect(data.maxY, 100);
  });

  testWidgets('a lone point between gaps is drawn as a dot', (tester) async {
    await _pump(
      tester,
      _card(
        series: const [
          AppChartSeries(points: [null, 7, null]),
        ],
      ),
    );
    final bar = _bars(tester).single;
    expect(bar.spots, const [FlSpot(1, 7)]);
    expect(bar.dotData.show, isTrue);
  });

  testWidgets('a reading never given draws an empty plot, not zero', (
    tester,
  ) async {
    await _pump(
      tester,
      _card(
        series: const [
          AppChartSeries(points: [null, null, null]),
        ],
      ),
    );
    expect(_bars(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a fixed scale it follows the data', (tester) async {
    await _pump(
      tester,
      const AppChartCard(
        title: 'RAM',
        icon: Icons.sd_card,
        value: '5,2',
        unit: 'GB',
        caption: 'mín. 5,1 · máx. 5,5 GB',
        series: [
          AppChartSeries(points: [5.1, 5.5, 5.2]),
        ],
        semanticLabel: 'RAM',
      ),
    );
    final data = _lines(tester);
    expect(data.minY, lessThanOrEqualTo(5.1));
    expect(data.maxY, greaterThanOrEqualTo(5.5));
  });

  testWidgets('a flat line still gets a scale', (tester) async {
    await _pump(
      tester,
      const AppChartCard(
        title: 'Bateria',
        icon: Icons.battery_full,
        value: '82',
        caption: 'mín. 82 % · máx. 82 %',
        series: [
          AppChartSeries(points: [82, 82]),
        ],
        semanticLabel: 'Bateria',
      ),
    );
    final data = _lines(tester);
    expect(data.maxY > data.minY, isTrue);
    expect(tester.takeException(), isNull);
  });

  testBothThemes('two series draw two lines and a legend', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await _pump(
      tester,
      _card(
        series: const [
          AppChartSeries(points: [34, 45, 41], legend: 'CPU'),
          AppChartSeries(
            points: [30, 31, 31],
            shade: AppChartShade.secondary,
            legend: 'Bateria',
          ),
        ],
      ),
      dark: dark,
    );
    final bars = _bars(tester);
    expect(bars, hasLength(2));
    // Both blue, told apart by shade.
    expect(bars[0].color, c.primary);
    expect(bars[1].color, c.chartSecondary);
    expect(bars[0].color, isNot(bars[1].color));
    expect(bars.every((b) => !b.belowBarData.show), isTrue);
    final area = _area(tester).lineBarsData.single;
    expect(area.belowBarData.color, c.primarySubtle);
    expect(area.spots, bars[0].spots);
    expect(find.byKey(AppChartCard.legendKey), findsOneWidget);
    expect(find.text('Bateria'), findsOneWidget);
    // "CPU" is both the title and a legend entry.
    expect(find.text('CPU'), findsNWidgets(2));
    // The legend dots follow the lines.
    final dots = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byKey(AppChartCard.legendKey),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((d) => (d.decoration as BoxDecoration).color);
    expect(dots, [c.primary, c.chartSecondary]);
  });

  testWidgets('one series has no legend', (tester) async {
    await _pump(tester, _card());
    expect(find.byKey(AppChartCard.legendKey), findsNothing);
  });

  testWidgets('no axis row without axis labels', (tester) async {
    await _pump(tester, _card(startLabel: null, endLabel: null));
    expect(find.byKey(AppChartCard.axisKey), findsNothing);
  });

  testBothThemes('the collecting label replaces the plot', (
    tester,
    dark,
  ) async {
    await _pump(tester, _card(collectingLabel: 'Coletando dados…'), dark: dark);
    expect(find.text('Coletando dados…'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
    expect(
      tester.getSize(find.byKey(AppChartCard.plotKey)).height,
      AppSizes.chartPlot,
    );
  });

  testWidgets('reads as the given label, not as its parts', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _card());
    expect(
      find.bySemanticsLabel('CPU, 37 %, mínimo 19 %, máximo 51 %'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('CPU'), findsNothing);
    final node = tester.getSemantics(find.byType(AppChartCard));
    expect(node.flagsCollection.isButton, isFalse);
    semantics.dispose();
  });

  testWidgets('is a button when it can be tapped', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await _pump(tester, _card(onTap: () => taps++));
    final node = tester.getSemantics(find.byType(AppChartCard));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.label, 'CPU, 37 %, mínimo 19 %, máximo 51 %');
    await tester.tap(find.byType(AppChartCard));
    expect(taps, 1);
    semantics.dispose();
  });

  group('measured on the frames', () {
    for (final (size, width) in [
      (AppChartSize.half, _halfWidth),
      (AppChartSize.full, _fullWidth),
    ]) {
      testWidgets('the ${size.name} card is 196 tall', (tester) async {
        await _pump(tester, _card(size: size), width: width);
        expect(tester.getSize(find.byType(AppChartCard)).height, 196);
        expect(tester.getSize(find.byKey(AppChartCard.plotKey)).height, 56);
      });
    }

    testWidgets('with a legend the card is 214 tall', (tester) async {
      await _pump(
        tester,
        _card(
          series: const [
            AppChartSeries(points: [1, 2], legend: 'CPU'),
            AppChartSeries(
              points: [2, 1],
              shade: AppChartShade.secondary,
              legend: 'Bateria',
            ),
          ],
        ),
      );
      expect(tester.getSize(find.byType(AppChartCard)).height, 214);
    });

    testWidgets('the collecting card keeps the 196 height', (tester) async {
      await _pump(tester, _card(collectingLabel: 'Coletando dados…'));
      expect(tester.getSize(find.byType(AppChartCard)).height, 196);
    });

    testWidgets('content sits 13 from the edge (12 + border)', (tester) async {
      await _pump(tester, _card());
      final card = tester.getTopLeft(find.byType(AppChartCard));
      final badge = tester.getTopLeft(find.byType(AppIconBox));
      expect(badge - card, const Offset(13, 13));
      final plot = tester.getTopLeft(find.byKey(AppChartCard.plotKey));
      expect(plot.dy - card.dy, 109);
      final axis = tester.getTopLeft(find.byKey(AppChartCard.axisKey));
      expect(axis.dy - card.dy, 171);
    });
  });

  testWidgets('text scale 2 on a half card does not overflow', (tester) async {
    await pumpApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: _halfWidth,
          child: _card(
            series: const [
              AppChartSeries(points: [1, 2], legend: 'CPU'),
              AppChartSeries(
                points: [2, 1],
                shade: AppChartShade.secondary,
                legend: 'Bateria',
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('a non-finite reading is a gap', () {
    const points = <double?>[1, double.nan, 3, double.infinity];
    for (final (name, lo, hi) in [
      ('with the data range', null, null),
      ('with a fixed scale', 0.0, 100.0),
    ]) {
      testWidgets(name, (tester) async {
        await _pump(
          tester,
          AppChartCard(
            title: 'CPU',
            icon: Icons.memory,
            value: '3',
            caption: 'mín. 1 · máx. 3',
            series: const [AppChartSeries(points: points)],
            semanticLabel: 'CPU',
            minY: lo,
            maxY: hi,
          ),
        );
        final data = _lines(tester);
        expect(data.lineBarsData, hasLength(2));
        expect(data.lineBarsData[0].spots, const [FlSpot(0, 1)]);
        expect(data.lineBarsData[1].spots, const [FlSpot(2, 3)]);
        expect(data.minY.isFinite, isTrue);
        expect(data.maxY.isFinite, isTrue);
        expect(data.maxY > data.minY, isTrue);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('layered as the frame', () {
    testWidgets('area, then grid, then lines', (tester) async {
      await _pump(tester, _card());
      final stack = tester.widget<Stack>(
        find
            .descendant(
              of: find.byKey(AppChartCard.plotKey),
              matching: find.byType(Stack),
            )
            .first,
      );
      expect(stack.children.map((w) => w.key), [
        AppChartCard.areaKey,
        AppChartCard.gridKey,
        AppChartCard.linesKey,
      ]);
    });

    testWidgets('grid lines sit at 2, 28 and 55', (tester) async {
      await _pump(tester, _card());
      final top = tester.getTopLeft(find.byKey(AppChartCard.plotKey)).dy;
      final lines = find.descendant(
        of: find.byKey(AppChartCard.gridKey),
        matching: find.byType(ColoredBox),
      );
      final ys = [
        for (var i = 0; i < 3; i++) tester.getTopLeft(lines.at(i)).dy - top,
      ]..sort();
      expect(lines, findsNWidgets(3));
      expect(ys, [2, 28, 55]);
    });
  });

  group('with a body', () {
    const bodyChild = ValueKey('body-child');
    AppChartCard bodyCard({String? caption = 'de 256 GB · 114 GB livres'}) =>
        AppChartCard(
          title: 'Armazenamento',
          icon: Icons.storage,
          value: '142',
          unit: 'GB',
          caption: caption,
          body: const SizedBox(key: bodyChild, height: 6),
          semanticLabel: 'Armazenamento, 142 GB',
        );

    testBothThemes('the body takes the place of the plot', (
      tester,
      dark,
    ) async {
      await _pump(tester, bodyCard(), dark: dark);
      expect(find.byKey(AppChartCard.bodyKey), findsOneWidget);
      expect(find.byKey(bodyChild), findsOneWidget);
      expect(find.byKey(AppChartCard.plotKey), findsNothing);
      expect(find.byType(LineChart), findsNothing);
      expect(find.byKey(AppChartCard.legendKey), findsNothing);
      expect(find.byKey(AppChartCard.axisKey), findsNothing);
      expect(find.text('142'), findsOneWidget);
      expect(find.text('de 256 GB · 114 GB livres'), findsOneWidget);
      // Same header as every chart: the solid blue badge.
      final badge = tester.widget<AppIconBox>(find.byType(AppIconBox));
      expect(badge.solid, isTrue);
      expect(badge.tone, AppTone.primary);
      // Where the plot of a chart card starts.
      final card = tester.getTopLeft(find.byType(AppChartCard));
      expect(tester.getTopLeft(find.byKey(bodyChild)).dy - card.dy, 109);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without a caption there is no caption line', (tester) async {
      await _pump(tester, bodyCard(caption: null));
      expect(find.text('de 256 GB · 114 GB livres'), findsNothing);
      expect(find.byKey(bodyChild), findsOneWidget);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('a long title stays whole on one line at text scale $scale', (
        tester,
      ) async {
        await pumpApp(
          tester,
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: SizedBox(width: _halfWidth, child: bodyCard()),
          ),
        );
        final title = tester.renderObject<RenderParagraph>(
          find.text('ARMAZENAMENTO'),
        );
        expect(title.didExceedMaxLines, isFalse);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('compact', () {
    // Measured in Inter, as the frame draws it.
    setUpAll(() async {
      final inter = FontLoader('Inter');
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
      }
      await inter.load();
    });

    const bar = ValueKey('compact-bar');
    AppChartCard compactCard() => const AppChartCard(
      title: 'Interno',
      icon: Icons.storage,
      value: '142',
      unit: 'GB',
      caption: 'de 256 GB · 114 GB livres',
      body: SizedBox(key: bar, height: 6),
      semanticLabel: 'Interno, 142 GB',
      compact: true,
    );

    testBothThemes('the reading sits beside the body, the caption under', (
      tester,
      dark,
    ) async {
      final c = dark ? AppColors.dark : AppColors.light;
      await _pump(tester, compactCard(), dark: dark);
      expect(find.text('INTERNO'), findsOneWidget);
      final badge = tester.widget<AppIconBox>(find.byType(AppIconBox));
      expect(badge.solid, isTrue);
      expect(badge.tone, AppTone.primary);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.storage)).color,
        c.onPrimary,
      );
      expect(find.byKey(AppChartCard.plotKey), findsNothing);
      expect(find.byKey(AppChartCard.axisKey), findsNothing);
      final value = tester.getRect(find.text('142'));
      final body = tester.getRect(find.byKey(bar));
      expect(body.left, greaterThan(value.right));
      expect(body.center.dy, closeTo(value.center.dy, 1));
      final caption = tester.getRect(find.text('de 256 GB · 114 GB livres'));
      expect(caption.top, greaterThan(value.bottom));
      expect(tester.widget<Text>(find.text('142')).style!.color, c.textPrimary);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is 100 tall, as the frame draws it', (tester) async {
      await _pump(tester, compactCard());
      expect(tester.getSize(find.byType(AppChartCard)).height, 100);
      final card = tester.getTopLeft(find.byType(AppChartCard));
      expect(
        tester.getTopLeft(find.byType(AppIconBox)) - card,
        const Offset(13, 13),
      );
      expect(tester.getTopLeft(find.text('142')).dy - card.dy, 45);
      expect(
        tester.getTopLeft(find.text('de 256 GB · 114 GB livres')).dy - card.dy,
        73,
      );
    });

    testWidgets('text scale 2 does not overflow', (tester) async {
      await pumpApp(
        tester,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(width: _halfWidth, child: compactCard()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(bar), findsOneWidget);
    });
  });

  group('multi-series, area, stepped and threshold', () {
    testBothThemes('a series accent colours its line and legend', (
      tester,
      dark,
    ) async {
      final c = dark ? AppColors.dark : AppColors.light;
      await _pump(
        tester,
        const AppChartCard(
          title: 'CPU',
          icon: Icons.memory,
          value: '37',
          semanticLabel: 'cpu',
          series: [
            AppChartSeries(
              points: [1, 2, 3],
              accent: AppAccent.violet,
              legend: 'big',
            ),
            AppChartSeries(
              points: [3, 2, 1],
              accent: AppAccent.green,
              legend: 'little',
            ),
          ],
        ),
        dark: dark,
      );
      final bars = _bars(tester);
      expect(bars.map((b) => b.color), [
        c.accent(AppAccent.violet),
        c.accent(AppAccent.green),
      ]);
      expect(find.byKey(AppChartCard.legendKey), findsOneWidget);
      expect(find.text('little'), findsOneWidget);
    });

    testBothThemes('the area chart fades every series', (tester, dark) async {
      final c = dark ? AppColors.dark : AppColors.light;
      await _pump(
        tester,
        const AppChartCard(
          title: 'RAM',
          icon: Icons.memory,
          value: '5',
          semanticLabel: 'ram',
          fill: AppChartFill.all,
          series: [
            AppChartSeries(points: [1, 2, 3], accent: AppAccent.sky),
            AppChartSeries(points: [3, 2, 1], accent: AppAccent.amber),
          ],
        ),
        dark: dark,
      );
      final areas = _area(tester).lineBarsData;
      expect(areas, hasLength(2));
      final gradient = areas.first.belowBarData.gradient! as LinearGradient;
      expect(gradient.colors.first.a, closeTo(AppOpacity.areaTop, .01));
      expect(
        gradient.colors.first.withValues(alpha: 1),
        c.accent(AppAccent.sky),
      );
      expect(gradient.colors.last.a, 0);
    });

    testWidgets('fill none draws no area', (tester) async {
      await _pump(
        tester,
        const AppChartCard(
          title: 'CPU',
          icon: Icons.memory,
          value: '1',
          semanticLabel: 'cpu',
          fill: AppChartFill.none,
          series: [
            AppChartSeries(points: [1, 2]),
          ],
        ),
      );
      expect(_area(tester).lineBarsData, isEmpty);
    });

    testWidgets('a stepped series is a step line, not a curve', (tester) async {
      await _pump(
        tester,
        const AppChartCard(
          title: 'Freq',
          icon: Icons.memory,
          value: '1',
          semanticLabel: 'freq',
          series: [
            AppChartSeries(points: [1, 2, 1], stepped: true),
            AppChartSeries(points: [1, 2, 1]),
          ],
        ),
      );
      final bars = _bars(tester);
      expect(bars[0].isStepLineChart, isTrue);
      expect(bars[0].isCurved, isFalse);
      expect(bars[1].isStepLineChart, isFalse);
      expect(bars[1].isCurved, isTrue);
    });

    testBothThemes('a threshold is a dashed line in its accent', (
      tester,
      dark,
    ) async {
      final c = dark ? AppColors.dark : AppColors.light;
      await _pump(
        tester,
        const AppChartCard(
          title: 'Temp',
          icon: Icons.memory,
          value: '41',
          semanticLabel: 'temp',
          threshold: 80,
          series: [
            AppChartSeries(points: [30, 41, 38]),
          ],
        ),
        dark: dark,
      );
      final line = _lines(tester).extraLinesData.horizontalLines.single;
      expect(line.y, 80);
      expect(line.color, c.accent(AppAccent.red));
      expect(line.dashArray, isNotEmpty);
      // The scale follows the data and the threshold.
      expect(_lines(tester).maxY, 80);
      expect(_area(tester).extraLinesData.horizontalLines, isEmpty);
    });

    testWidgets('plotHeight sets the plot height', (tester) async {
      await _pump(
        tester,
        AppChartCard(
          title: 'CPU',
          icon: Icons.memory,
          value: '1',
          semanticLabel: 'cpu',
          plotHeight: AppSizes.chartTall,
          series: [
            const AppChartSeries(points: [1, 2]),
          ],
        ),
      );
      expect(
        tester.getSize(find.byKey(AppChartCard.plotKey)).height,
        AppSizes.chartTall,
      );
    });
  });
}

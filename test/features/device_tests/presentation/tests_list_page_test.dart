import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/features/device_tests/application/tests_list_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_results_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_results.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/tests_list_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/tests_summary_hero.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_tile.dart';

const _s = DeviceTestsStringsPt();
final _now = DateTime(2026, 12, 9, 15);
final _at = DateTime(2026, 12, 9, 14, 32);
final _later = DateTime(2026, 12, 9, 14, 35);

class _Results implements TestResultsRepository {
  final runs = <DeviceTest, TestRun>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<Map<DeviceTest, TestRun>> all() async => Map.of(runs);

  @override
  Future<void> save(TestRun run) async {
    runs[run.test] = run;
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;
}

class _Capabilities implements TestCapabilitiesRepository {
  _Capabilities(this.value);

  final TestCapabilities value;

  @override
  Future<TestCapabilities> read() async => value;
}

/// The runs of frame 36: 10 passed and 2 failed out of 25 available
/// (Digital is unavailable).
Map<DeviceTest, TestRun> _frameRuns() {
  TestRun run(DeviceTest t, TestResult r, [DateTime? at]) =>
      TestRun(test: t, result: r, at: at ?? _at);
  return {
    for (final t in [
      DeviceTest.display,
      DeviceTest.touchscreen,
      DeviceTest.multitouch,
      DeviceTest.loudspeaker,
      DeviceTest.lightSensor,
      DeviceTest.proximity,
      DeviceTest.charging,
      DeviceTest.bluetooth,
      DeviceTest.volumeUp,
      DeviceTest.accelerometer,
    ])
      t: run(t, TestResult.passed),
    DeviceTest.earpiece: run(DeviceTest.earpiece, TestResult.failed, _later),
    DeviceTest.flashlight: run(
      DeviceTest.flashlight,
      TestResult.failed,
      _later,
    ),
  };
}

const _android = TestCapabilities(unavailable: {DeviceTest.fingerprint});

Future<_Results> _pump(
  WidgetTester tester, {
  bool dark = false,
  Size size = AppScreen.designSize,
  double textScale = 1,
  TestCapabilities capabilities = _android,
  Map<DeviceTest, TestRun>? runs,
  ValueChanged<DeviceTest>? onOpen,
  ValueChanged<DeviceTest>? onTestAll,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(
    () => ScreenUtilPlus.configure(
      data: const MediaQueryData(size: AppScreen.designSize),
      designSize: AppScreen.designSize,
    ),
  );
  final results = _Results()..runs.addAll(runs ?? _frameRuns());
  final bloc = TestsListBloc(
    ReadTestsOverview(results, _Capabilities(capabilities)),
    WatchTestResults(results),
  )..add(const TestsListStarted());
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: AppScreen.designSize,
      minTextAdapt: true,
      builder: (_, _) => MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              // Closed when the tree is torn down (awaiting close in a
              // tear-down hangs: nothing pumps the fake clock there).
              body: BlocProvider(
                create: (_) => bloc,
                child: TestsListPage(
                  onOpen: onOpen ?? (_) {},
                  onTestAll: onTestAll ?? (_) {},
                  now: () => _now,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return results;
}

Finder _row(DeviceTest t) => find.byKey(TestsListPage.rowKey(t));

TestTile _rowOf(WidgetTester tester, DeviceTest t) =>
    tester.widget<TestTile>(_row(t));

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'renders the hero, the groups and a tile per test (${dark ? 'dark' : 'light'})',
      (tester) async {
        // Tall enough for every row to be built.
        await _pump(tester, dark: dark, size: const Size(390, 2400));

        expect(find.text(_s.testAll), findsOneWidget);
        expect(find.text(_s.testsOverline.toUpperCase()), findsOneWidget);
        final overlines = [
          for (final g in TestGroup.values) _s.group(g).toUpperCase(),
        ];
        final tops = [
          for (final o in overlines) tester.getTopLeft(find.text(o)).dy,
        ];
        expect(tops, orderedEquals([...tops]..sort()));
        expect(find.byType(TestTile), findsNWidgets(DeviceTest.values.length));
        for (final t in DeviceTest.values) {
          expect(_row(t), findsOneWidget, reason: '$t');
        }
        // Tiles follow the enum order, two to a row.
        final rowTops = [
          for (final t in DeviceTest.values) tester.getTopLeft(_row(t)).dy,
        ];
        expect(rowTops, orderedEquals([...rowTops]..sort()));
        expect(
          tester.getTopLeft(_row(DeviceTest.display)).dy,
          tester.getTopLeft(_row(DeviceTest.touchscreen)).dy,
        );

        final digital = _rowOf(tester, DeviceTest.fingerprint);
        expect(digital.onTap, isNull);
        expect(digital.badge, TestBadge.unavailable);
        expect(digital.badgeLabel, _s.unavailable);
        expect(digital.semanticsHint, _s.unavailableDetail);

        final tela = _rowOf(tester, DeviceTest.display);
        expect(tela.badge, TestBadge.passed);
        expect(tela.semanticsHint, 'Hoje, 14:32');
        final earpiece = _rowOf(tester, DeviceTest.earpiece);
        expect(earpiece.badge, TestBadge.failed);
        expect(earpiece.title, 'Alto-falante de ligação');
        final mic = _rowOf(tester, DeviceTest.microphone);
        expect(mic.badge, TestBadge.notTested);
        expect(mic.badgeLabel, _s.testPill);
        expect(mic.semanticsHint, _s.neverTested);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the summary counts the available tests', (tester) async {
    await _pump(tester);
    expect(find.text('10 de 25 passaram'), findsOneWidget);
    expect(find.text('2 falharam · último teste hoje, 14:35'), findsOneWidget);
    final bar = tester.widget<FractionallySizedBox>(
      find.byKey(TestsSummaryHero.progressKey),
    );
    expect(bar.widthFactor, closeTo(10 / 25, .001));
  });

  testWidgets('without a run the summary reads 0 passed', (tester) async {
    await _pump(tester, runs: const {});
    expect(find.text('0 de 25 passaram'), findsOneWidget);
  });

  testWidgets('tapping an available row opens it; a disabled one does not', (
    tester,
  ) async {
    final opened = <DeviceTest>[];
    await _pump(tester, size: const Size(390, 2400), onOpen: opened.add);
    await tester.tap(_row(DeviceTest.touchscreen));
    await tester.tap(_row(DeviceTest.fingerprint), warnIfMissed: false);
    await tester.pump();
    expect(opened, [DeviceTest.touchscreen]);
  });

  testWidgets('"Testar tudo" opens the first available test', (tester) async {
    final started = <DeviceTest>[];
    await _pump(
      tester,
      capabilities: const TestCapabilities(
        unavailable: {DeviceTest.display, DeviceTest.fingerprint},
      ),
      onTestAll: started.add,
    );
    await tester.tap(find.text(_s.testAll));
    expect(started, [DeviceTest.touchscreen]);
  });

  testWidgets('a result saved while the list is open updates its row', (
    tester,
  ) async {
    final results = await _pump(tester, runs: const {});
    expect(_rowOf(tester, DeviceTest.display).badge, TestBadge.notTested);

    await tester.runAsync(
      () => results.save(
        TestRun(test: DeviceTest.display, result: TestResult.failed, at: _at),
      ),
    );
    await tester.pumpAndSettle();

    final row = _rowOf(tester, DeviceTest.display);
    expect(row.badge, TestBadge.failed);
    expect(row.semanticsHint, 'Hoje, 14:32');
    expect(find.text('1 falhou · último teste hoje, 14:32'), findsOneWidget);
  });

  testWidgets('under the iOS capabilities only 3 rows are enabled', (
    tester,
  ) async {
    await _pump(
      tester,
      // The test font is wide: the 13 "Não disponível" subtitles wrap.
      size: const Size(390, 3000),
      capabilities: const TestCapabilities.flutterOnly(),
      runs: const {},
    );
    final enabled = [
      for (final t in DeviceTest.values)
        if (_rowOf(tester, t).onTap != null) t,
    ];
    expect(enabled, [
      DeviceTest.display,
      DeviceTest.touchscreen,
      DeviceTest.multitouch,
    ]);
    expect(find.text('0 de 3 passaram'), findsOneWidget);
  });

  testWidgets('tiles are buttons and groups are headers to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, size: const Size(390, 2400));
    expect(
      tester.getSemantics(_row(DeviceTest.display)),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: true),
    );
    expect(
      tester.getSemantics(_row(DeviceTest.fingerprint)),
      isSemantics(isButton: false, hasEnabledState: true, isEnabled: false),
    );
    expect(
      tester.getSemantics(find.text(_s.group(TestGroup.sound).toUpperCase())),
      isSemantics(isHeader: true),
    );
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets(
      'text scale 2.0 at 360×640 does not overflow (${dark ? 'dark' : 'light'})',
      (tester) async {
        await _pump(
          tester,
          dark: dark,
          size: const Size(360, 640),
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        await tester.dragUntilVisible(
          _row(DeviceTest.volumeDown),
          find.byType(Scrollable).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}

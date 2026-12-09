import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/features/device_tests/application/test_session_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_results_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/save_test_result.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_actions.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_header.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_hero.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_scaffold.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';

const _s = DeviceTestsStringsPt();
final _at = DateTime(2026, 12, 9, 14, 32);
const _liveKey = ValueKey('live');

class _Results implements TestResultsRepository {
  final runs = <DeviceTest, TestRun>{};

  @override
  Future<Map<DeviceTest, TestRun>> all() async => Map.of(runs);

  @override
  Future<void> save(TestRun run) async => runs[run.test] = run;

  @override
  Stream<void> get changes => const Stream.empty();
}

class _Capabilities implements TestCapabilitiesRepository {
  _Capabilities(this.value);

  final TestCapabilities value;

  @override
  Future<TestCapabilities> read() async => value;
}

/// What the scaffold reported to its page.
final class _Calls {
  final left = <DeviceTest?>[];
  var closed = 0;
}

/// Pumps a [test] screen the way a test page builds it: the session bloc
/// above a scaffold whose actions are the auto (or confirm) bottom bar.
Future<(_Results, _Calls)> _pump(
  WidgetTester tester, {
  DeviceTest test = DeviceTest.touchscreen,
  TestCapabilities capabilities = const TestCapabilities(),
  bool dark = false,
  Size size = AppScreen.designSize,
  double textScale = 1,
  bool fillLive = false,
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
  final results = _Results();
  final calls = _Calls();
  final read = ReadTestsOverview(results, _Capabilities(capabilities));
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
            child: BlocProvider(
              create: (_) => TestSessionBloc(
                [test],
                read,
                SaveTestResult(results),
                now: () => _at,
              )..add(const TestSessionStarted()),
              child: Builder(
                builder: (context) {
                  final session = context.read<TestSessionBloc>();
                  return TestScaffold(
                    test: test,
                    instruction: _s.instruction(test),
                    fillLive: fillLive,
                    live: fillLive
                        ? const SizedBox.expand(key: _liveKey)
                        : const TestHero(
                            key: _liveKey,
                            icon: Icons.touch_app,
                            tone: AppTone.primary,
                            title: 'live',
                          ),
                    actions: test.kind == TestKind.auto
                        ? TestActions.auto(
                            failedLabel: _s.failed,
                            repeatLabel: _s.retry,
                            onFailed: () => session.add(
                              const TestFinished(TestResult.failed),
                            ),
                            onRepeat: () {},
                          )
                        : TestActions.confirm(
                            question: _s.question(test),
                            failedLabel: _s.failed,
                            passedLabel: _s.passed,
                            onFailed: () => session.add(
                              const TestFinished(TestResult.failed),
                            ),
                            onPassed: () => session.add(
                              const TestFinished(TestResult.passed),
                            ),
                          ),
                    onLeave: calls.left.add,
                    onClose: () => calls.closed++,
                    resultBody: (run) => _s.resultBody(run.test, run.result),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return (results, calls);
}

void main() {
  group('running', () {
    for (final dark in [false, true]) {
      testWidgets('shows the header, instruction, live area and actions '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        await _pump(tester, dark: dark);
        expect(find.text(_s.name(DeviceTest.touchscreen)), findsOneWidget);
        expect(
          find.text(_s.instruction(DeviceTest.touchscreen)),
          findsOneWidget,
        );
        expect(find.byKey(_liveKey), findsOneWidget);
        expect(find.text(_s.skip), findsOneWidget);
        expect(find.text(_s.failed), findsOneWidget);
        expect(find.text(_s.retry), findsOneWidget);
        expect(find.byType(TestResultView), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('lays out like frame 39: header 60, instruction, then the '
        'live area padded 24 above the 76 bar', (tester) async {
      await _pump(tester);
      expect(tester.getSize(find.byType(TestHeader)).height, 60);
      final instruction = tester.getRect(
        find.text(_s.instruction(DeviceTest.touchscreen)),
      );
      expect(instruction.left, 24);
      expect(instruction.top, 60 + 4);
      final bar = tester.getRect(find.byKey(TestActionBar.barKey));
      expect(bar.height, 76);
      expect(bar.bottom, AppScreen.designSize.height);
      final live = tester.getRect(find.byKey(TestScaffold.liveKey));
      expect(live.left, 0);
      expect(live.width, AppScreen.designSize.width);
      expect(live.bottom, bar.top);
      expect(live.top, instruction.bottom + 8);
    });

    testWidgets('Pular saves skipped and leaves for the next test', (
      tester,
    ) async {
      final (results, calls) = await _pump(tester);
      await tester.tap(find.text(_s.skip));
      await tester.pump();
      expect(results.runs[DeviceTest.touchscreen]?.result, TestResult.skipped);
      expect(calls.left, [DeviceTest.multitouch]);
    });

    testWidgets('X closes without saving', (tester) async {
      final (results, calls) = await _pump(tester);
      await tester.tap(find.byKey(TestHeader.closeKey));
      await tester.pump();
      expect(calls.closed, 1);
      expect(results.runs, isEmpty);
      expect(calls.left, isEmpty);
    });

    testWidgets('Android back closes without saving', (tester) async {
      final (results, calls) = await _pump(tester);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(calls.closed, 1);
      expect(results.runs, isEmpty);
      expect(find.byType(TestScaffold), findsOneWidget);
    });

    testWidgets('a filling live area takes the whole padded area', (
      tester,
    ) async {
      await _pump(tester, fillLive: true);
      final area = tester.getRect(find.byKey(TestScaffold.liveKey));
      final live = tester.getRect(find.byKey(_liveKey));
      expect(live, area.deflate(24));
    });

    testWidgets('the close button and Pular are buttons in semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      for (final label in [_s.close, _s.skip]) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(node.flagsCollection.isButton, isTrue, reason: label);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      }
      expect(
        find.bySemanticsLabel(_s.instruction(DeviceTest.touchscreen)),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('result', () {
    for (final dark in [false, true]) {
      testWidgets('Falhou on an auto test shows the failed result '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        final (results, _) = await _pump(tester, dark: dark);
        await tester.tap(find.text(_s.failed));
        await tester.pump();
        expect(results.runs[DeviceTest.touchscreen]?.result, TestResult.failed);
        final view = tester.widget<TestResultView>(find.byType(TestResultView));
        expect(view.passed, isFalse);
        expect(
          find.text(_s.resultTitle(DeviceTest.touchscreen, TestResult.failed)),
          findsOneWidget,
        );
        expect(find.text(_s.resultHeading), findsOneWidget);
        expect(find.text(_s.testedChip(_at, _at, 1, 16)), findsOneWidget);
        expect(find.text(_s.nextTest), findsOneWidget);
        // The live area, its bar and Pular make way for the result.
        expect(find.byKey(_liveKey), findsNothing);
        expect(find.text(_s.skip), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Passou shows the passed result with the page body', (
      tester,
    ) async {
      await _pump(tester, test: DeviceTest.display);
      await tester.tap(find.text(_s.passed));
      await tester.pump();
      expect(
        find.text(_s.resultTitle(DeviceTest.display, TestResult.passed)),
        findsOneWidget,
      );
      expect(
        find.text(_s.resultBody(DeviceTest.display, TestResult.passed)),
        findsOneWidget,
      );
    });

    testWidgets('Próximo teste leaves for the next test', (tester) async {
      final (_, calls) = await _pump(tester);
      await tester.tap(find.text(_s.failed));
      await tester.pump();
      await tester.tap(find.text(_s.nextTest));
      await tester.pump();
      expect(calls.left, [DeviceTest.multitouch]);
    });

    testWidgets('shows "Concluir" when no test comes next', (tester) async {
      final (_, calls) = await _pump(
        tester,
        test: DeviceTest.multitouch,
        capabilities: const TestCapabilities.flutterOnly(),
      );
      await tester.tap(find.text(_s.failed));
      await tester.pump();
      expect(find.text(_s.finish), findsOneWidget);
      expect(find.text(_s.nextTest), findsNothing);
      await tester.tap(find.text(_s.finish));
      await tester.pump();
      expect(calls.left, [null]);
    });

    testWidgets('a double tap on Próximo teste leaves once', (tester) async {
      final (_, calls) = await _pump(tester);
      await tester.tap(find.text(_s.failed));
      await tester.pump();
      await tester.tap(find.text(_s.nextTest));
      await tester.tap(find.text(_s.nextTest));
      await tester.pump();
      await tester.pump();
      expect(calls.left, [DeviceTest.multitouch]);
    });

    testWidgets('a double tap on Pular leaves once', (tester) async {
      final (_, calls) = await _pump(tester);
      await tester.tap(find.text(_s.skip));
      await tester.tap(find.text(_s.skip), warnIfMissed: false);
      await tester.pump();
      await tester.pump();
      expect(calls.left, [DeviceTest.multitouch]);
    });

    testWidgets('Repetir returns to the live area', (tester) async {
      await _pump(tester);
      await tester.tap(find.text(_s.failed));
      await tester.pump();
      await tester.tap(find.text(_s.retry));
      await tester.pump();
      expect(find.byType(TestResultView), findsNothing);
      expect(find.byKey(_liveKey), findsOneWidget);
      expect(find.text(_s.skip), findsOneWidget);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('text scale 2 at 360 × 640 does not overflow '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      await _pump(
        tester,
        test: DeviceTest.display,
        dark: dark,
        size: const Size(360, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(_s.passed));
      await tester.pump();
      expect(find.byType(TestResultView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('at text scale 2 a filling live area keeps half the space '
      'and scrolls with the instruction', (tester) async {
    await _pump(
      tester,
      test: DeviceTest.display,
      size: const Size(360, 640),
      textScale: 2,
      fillLive: true,
    );
    expect(tester.takeException(), isNull);
    final header = tester.getRect(find.byType(TestHeader));
    final bar = tester.getRect(find.byKey(TestActionBar.barKey));
    final question = tester.getRect(find.text(_s.question(DeviceTest.display)));
    final space = question.top - header.bottom;
    expect(
      tester.getSize(find.byKey(_liveKey, skipOffstage: false)).height,
      greaterThanOrEqualTo(space / 2),
    );
    expect(bar.bottom, moreOrLessEquals(640));
  });
}

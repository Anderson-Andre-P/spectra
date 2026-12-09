import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/features/device_tests/application/tests_list_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/tests_overview.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_results_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_results.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/widgets/tests_shortcut_card.dart';

const _s = DeviceTestsStringsPt();

class _Results implements TestResultsRepository {
  @override
  Future<Map<DeviceTest, TestRun>> all() async => {};

  @override
  Future<void> save(TestRun run) async {}

  @override
  Stream<void> get changes => const Stream.empty();
}

class _Capabilities implements TestCapabilitiesRepository {
  @override
  Future<TestCapabilities> read() async => const TestCapabilities();
}

/// 7 of the 16 tests passed (frame 37).
TestsOverview _overview() {
  final at = DateTime(2026, 12, 9, 14, 32);
  return TestsOverview(
    runs: {
      for (final t in DeviceTest.values.take(7))
        t: TestRun(test: t, result: TestResult.passed, at: at),
    },
    capabilities: const TestCapabilities(),
  );
}

Future<TestsListBloc> _pump(
  WidgetTester tester, {
  bool dark = false,
  Size size = AppScreen.designSize,
  double textScale = 1,
  TestsListState? state,
  VoidCallback? onTap,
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
  final bloc = TestsListBloc(
    ReadTestsOverview(_Results(), _Capabilities()),
    WatchTestResults(_Results()),
  );
  if (state != null) bloc.emit(state);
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
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.x2l),
                  child: TestsShortcutCard(onTap: onTap ?? () {}),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return bloc;
}

final _ready = TestsListState(
  status: TestsListStatus.ready,
  overview: _overview(),
);

void main() {
  for (final dark in [false, true]) {
    testWidgets('shows the counts in a primary outline '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      await _pump(tester, dark: dark, state: _ready);
      expect(find.text(_s.shortcutTitle), findsOneWidget);
      expect(
        find.text('Tela, som, sensores, botões e mais · 7 de 16 passaram'),
        findsOneWidget,
      );
      final outline = tester.widget<Container>(
        find.byKey(TestsShortcutCard.outlineKey),
      );
      final border = (outline.decoration! as BoxDecoration).border! as Border;
      final primary = (dark ? AppColors.dark : AppColors.light).primary;
      expect(border.top.color, primary);
      expect(border.top.width, AppSizes.testShortcutBorder);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('before the counts are read shows the description', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(_s.shortcutDescription), findsOneWidget);
  });

  testWidgets('follows the bloc when the counts change', (tester) async {
    final bloc = await _pump(tester);
    bloc.emit(_ready);
    await tester.pump();
    expect(
      find.text('Tela, som, sensores, botões e mais · 7 de 16 passaram'),
      findsOneWidget,
    );
  });

  testWidgets('tapping it calls onTap', (tester) async {
    var taps = 0;
    await _pump(tester, state: _ready, onTap: () => taps++);
    await tester.tap(find.byType(TestsShortcutCard));
    expect(taps, 1);
  });

  testWidgets('is one button to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, state: _ready);
    expect(
      tester.getSemantics(find.byType(TestsShortcutCard)),
      isSemantics(
        label:
            '${_s.shortcutTitle}\n'
            'Tela, som, sensores, botões e mais · 7 de 16 passaram',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
      ),
    );
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('text scale 2.0 at 360×640 does not overflow', (tester) async {
    await _pump(
      tester,
      size: const Size(360, 640),
      textScale: 2,
      state: _ready,
    );
    expect(tester.takeException(), isNull);
  });
}

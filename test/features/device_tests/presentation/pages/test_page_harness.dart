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

final testPageAt = DateTime(2026, 12, 9, 14, 32);

class FakeTestResults implements TestResultsRepository {
  final runs = <DeviceTest, TestRun>{};

  @override
  Future<Map<DeviceTest, TestRun>> all() async => Map.of(runs);

  @override
  Future<void> save(TestRun run) async => runs[run.test] = run;

  @override
  Stream<void> get changes => const Stream.empty();
}

class FakeTestCapabilities implements TestCapabilitiesRepository {
  FakeTestCapabilities([this.value = const TestCapabilities()]);

  final TestCapabilities value;

  @override
  Future<TestCapabilities> read() async => value;
}

/// What a page reported to its route.
final class TestPageCalls {
  final left = <DeviceTest?>[];
  var closed = 0;
}

/// Pumps a test page the way its route builds it: its [TestSessionBloc]
/// and the blocs of [providers] above [page], on the frame-sized phone.
Future<(FakeTestResults, TestPageCalls)> pumpTestPage(
  WidgetTester tester, {
  required DeviceTest test,
  required List<BlocProvider> providers,
  required Widget Function(TestPageCalls calls) page,
  bool dark = false,
  double textScale = 1,
  Size size = AppScreen.designSize,
  FakeTestResults? results,
  List<DeviceTest>? tests,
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
  final stored = results ?? FakeTestResults();
  final calls = TestPageCalls();
  final read = ReadTestsOverview(stored, FakeTestCapabilities());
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
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => TestSessionBloc(
                    tests ?? [test],
                    read,
                    SaveTestResult(stored),
                    now: () => testPageAt,
                  )..add(const TestSessionStarted()),
                ),
                ...providers,
              ],
              child: page(calls),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return (stored, calls);
}

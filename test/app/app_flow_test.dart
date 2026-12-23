import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show LicensePage;
import 'package:go_router/go_router.dart';
import 'package:spectra/app/app.dart';
import 'package:spectra/app/navigation/app_router.dart';
import 'package:spectra/app/navigation/app_routes.dart';
import 'package:spectra/app/navigation/device_test_pages.dart';
import 'package:spectra/core/di/injection_container.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/widgets/app_bottom_nav.dart';
import 'package:spectra/core/widgets/app_metric_tile.dart';
import 'package:spectra/core/widgets/app_segmented_control.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/features/device/application/dashboard_bloc.dart';
import 'package:spectra/features/device/domain/entities/reading_sample.dart';
import 'package:spectra/features/home/presentation/pages/home_shell.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';
import 'package:spectra/features/device/domain/repositories/permission_repository.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_pt.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/home/presentation/home_strings_es.dart';
import 'package:spectra/features/home/presentation/home_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/cpu_page.dart';
import 'package:spectra/features/device/presentation/pages/hardware_page.dart';
import 'package:spectra/features/device/presentation/pages/sensors_page.dart';
import 'package:spectra/features/device/presentation/pages/overview_page.dart';
import 'package:spectra/features/device/presentation/pages/system_page.dart';
import 'package:spectra/features/device_tests/application/test_session_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/display_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/multitouch_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/tests_list_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/touchscreen_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/tests_shortcut_card.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_header.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_scaffold.dart';
import 'package:spectra/features/settings/application/preferences_bloc.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';
import 'package:spectra/features/settings/domain/usecases/save_language.dart';
import 'package:spectra/features/settings/domain/usecases/save_theme.dart';
import 'package:spectra/features/settings/presentation/about_strings_pt.dart';
import 'package:spectra/features/settings/presentation/help_strings_pt.dart';
import 'package:spectra/features/settings/presentation/pages/about_page.dart';
import 'package:spectra/features/settings/presentation/pages/help_page.dart';
import 'package:spectra/features/settings/presentation/pages/settings_page.dart';
import 'package:spectra/features/settings/presentation/settings_strings_pt.dart';
import 'package:spectra/features/splash/presentation/pages/splash_page.dart';

import '../helpers/phone_screen.dart';

/// A phone with a Tensor G3 and a 82% battery; every other section is
/// unavailable, as on a device that restricts it.
class _FakeChannel implements DeviceChannel {
  @override
  Future<Map<String, Object?>> read(String section) async => switch (section) {
    'device' => {'model': 'Pixel 8 Pro', 'manufacturer': 'google'},
    'cpu' => {
      'chipset': 'Tensor G3',
      'coreCount': 1,
      'cores': [
        {'index': 0, 'maxKhz': 2910000, 'curKhz': 2910000},
      ],
    },
    'battery' => {'levelPercent': 82, 'status': 'discharging'},
    'sensors' => {
      'total': 3,
      'available': ['light'],
    },
    'app' => {'versionName': '1.0.0', 'versionCode': 1},
    'system' => {'androidVersion': '15', 'apiLevel': 35},
    _ => throw const UnavailableException('not faked'),
  };

  @override
  Stream<Map<String, Object?>> sensors() => const Stream.empty();

  @override
  Future<void> openLocationSettings() async {}

  @override
  Future<List<Map<String, Object?>>> history(DateTime since) async => const [];

  @override
  Future<void> startHistory() async {}

  @override
  Future<void> stopHistory() async {}

  @override
  Future<bool> historyEnabled() async => false;

  @override
  Future<void> setHistoryEnabled(bool on) async {}
}

/// Both permissions denied and not yet asked; "not now" is remembered.
class _DeniedPermissions implements PermissionRepository {
  final declined = <AppPermission>{};

  @override
  Future<PermissionStatus> status(AppPermission p) async => PermissionStatus(
    state: PermissionState.denied,
    declined: declined.contains(p),
  );

  @override
  Future<PermissionStatus> request(AppPermission p) => status(p);

  @override
  Future<void> decline(AppPermission p) async => declined.add(p);

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> openLocationSettings() async {}
}

Future<GoRouter> _start(WidgetTester tester) async {
  await sl.reset();
  SharedPreferences.setMockInitialValues({});
  setupDependencies(await SharedPreferences.getInstance());
  await sl.unregister<DeviceChannel>();
  sl.registerSingleton<DeviceChannel>(_FakeChannel());
  await sl.unregister<PermissionRepository>();
  sl.registerSingleton<PermissionRepository>(_DeniedPermissions());
  usePhoneScreen(tester);
  final router = AppRouter.create();
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => PreferencesBloc(
        initial: const AppPreferences(language: LanguageChoice.ptBr),
        saveTheme: sl<SaveTheme>(),
        saveLanguage: sl<SaveLanguage>(),
      ),
      child: App(router: router),
    ),
  );
  return router;
}

Future<void> _leaveSplash(
  WidgetTester tester, {
  bool keepNotice = false,
}) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  // The Home offers the notification notice on the first visit.
  if (!keepNotice) {
    await tester.tap(find.text(const DeviceStringsPt().permissionNotNow));
    await tester.pumpAndSettle();
  }
}

/// A stand-in test screen (the real ones come with each test): the shared
/// scaffold on its session, leaving the way the real pages do.
Widget _placeholderTest(BuildContext context, DeviceTest test) => BlocProvider(
  create: (_) =>
      sl<TestSessionBloc>(param1: [test])..add(const TestSessionStarted()),
  child: Builder(
    builder: (context) => TestScaffold(
      test: test,
      body: Text('placeholder ${test.slug}'),
      actions: const SizedBox.shrink(),
      onLeave: (next) => leaveTest(context, next),
      onClose: () => closeTest(context),
      resultBody: (_) => '',
    ),
  ),
);

/// The test screens the app ships, put back after each test that changes
/// them. Lazy, like every top-level final: first read before any change.
final _realPages = Map.of(deviceTestPages);

/// Call before changing [deviceTestPages].
void _restorePagesAfterTest() {
  final real = _realPages;
  addTearDown(
    () => deviceTestPages
      ..clear()
      ..addAll(real),
  );
}

/// Gives [tests] the stand-in screen until the test ends.
void _usePlaceholders(Iterable<DeviceTest> tests) {
  _restorePagesAfterTest();
  for (final t in tests) {
    deviceTestPages[t] = _placeholderTest;
  }
}

/// Takes the screen away from [tests] until the test ends.
void _withoutScreens(Iterable<DeviceTest> tests) {
  _restorePagesAfterTest();
  tests.forEach(deviceTestPages.remove);
}

/// Opens Sistema › Testes and waits for the list.
Future<void> _openTestsTab(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-3')));
  await tester.pumpAndSettle();
  // The tabs scroll sideways; Testes is the last one.
  final tab = find.text(const DeviceStringsPt().tabTests);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

/// The path on screen, pushed routes included.
String _path(GoRouter router) => router.state.uri.path;

void main() {
  tearDown(() => sl.reset());

  testWidgets('opens on the splash, then lands on the home tab', (
    tester,
  ) async {
    await _start(tester);
    expect(find.byType(SplashPage), findsOneWidget);

    await _leaveSplash(tester);
    expect(find.byType(OverviewPage), findsOneWidget);
    expect(find.text('Pixel 8 Pro'), findsWidgets);
  });

  testWidgets('the home shows the dashboard fed by the overview', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);
    expect(find.byType(AppSegmentedControl<DashboardPeriod>), findsOneWidget);
    // The battery reading reached the dashboard tile, with no history yet.
    final batteryTile = find.byKey(OverviewPage.batteryTileKey);
    await tester.scrollUntilVisible(batteryTile, 200);
    final battery = tester.widget<AppMetricTile>(batteryTile);
    expect(battery.label, const DeviceStringsPt().battery);
    expect(battery.value, '82');
    expect(battery.unit, '%');
  });

  testWidgets('the home offers the notification notice once', (tester) async {
    await _start(tester);
    await _leaveSplash(tester, keepNotice: true);
    const pt = DeviceStringsPt();
    expect(find.text(pt.notificationNoticeTitle), findsOneWidget);

    await tester.tap(find.text(pt.permissionNotNow));
    await tester.pumpAndSettle();
    expect(find.text(pt.notificationNoticeTitle), findsNothing);

    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-0')));
    await tester.pumpAndSettle();
    expect(find.byType(OverviewPage), findsOneWidget);
    expect(find.text(pt.notificationNoticeTitle), findsNothing);
  });

  testWidgets('on iOS the home offers no notification notice', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await _start(tester);
      await _leaveSplash(tester, keepNotice: true);
      expect(find.byType(OverviewPage), findsOneWidget);
      expect(
        find.text(const DeviceStringsPt().notificationNoticeTitle),
        findsNothing,
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a home card opens its detail', (tester) async {
    await _start(tester);
    await _leaveSplash(tester);

    await tester.tap(find.byKey(OverviewPage.cpuCardKey));
    await tester.pumpAndSettle();
    expect(find.byType(CpuPage), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(CpuPage), findsNothing);
  });

  testWidgets('every overview reading feeds the dashboard', (tester) async {
    await _start(tester);
    await _leaveSplash(tester);
    final dashboard = tester
        .element(find.byType(HomeShell))
        .read<DashboardBloc>();
    expect(dashboard.state.series[Reading.battery]?.current, 82);
  });

  testWidgets('the bottom bar moves between the four tabs', (tester) async {
    await _start(tester);
    await _leaveSplash(tester);

    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-1')));
    await tester.pumpAndSettle();
    expect(find.byType(HardwarePage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-2')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorsPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-3')));
    await tester.pumpAndSettle();
    expect(find.byType(SystemPage), findsOneWidget);
  });

  testWidgets('a hardware part opens its detail and back returns', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);
    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text(const DeviceStringsPt().cpu.toUpperCase()));
    await tester.pumpAndSettle();
    expect(find.byType(CpuPage), findsOneWidget);
    expect(find.text('TENSOR G3'), findsWidgets);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(HardwarePage), findsOneWidget);
  });

  testWidgets('back from the splash target never returns to the splash', (
    tester,
  ) async {
    final router = await _start(tester);
    await _leaveSplash(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, AppRoutes.home);
    expect(find.byType(SplashPage), findsNothing);
  });

  testWidgets('changing the language relabels the open screen at once', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);
    expect(find.text(const HomeStringsPt().tabDashboard), findsOneWidget);

    tester
        .element(find.byType(App))
        .read<PreferencesBloc>()
        .add(const LanguageChanged(LanguageChoice.es));
    await tester.pumpAndSettle();

    // "Dashboard" is the same in English, so the check uses Spanish.
    expect(find.text(const HomeStringsEs().tabDashboard), findsOneWidget);
    expect(find.text(const HomeStringsPt().tabDashboard), findsNothing);
  });

  testWidgets('the gear opens settings without the bottom bar, back returns', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);

    await tester.tap(find.byTooltip(const DeviceStringsPt().settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(AppBottomNav), findsNothing);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(OverviewPage), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('settings opens the help center, which filters and goes back', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);
    await tester.tap(find.byTooltip(const DeviceStringsPt().settings));
    await tester.pumpAndSettle();

    await tester.tap(find.text(const SettingsStringsPt().helpCenter));
    await tester.pumpAndSettle();
    expect(find.byType(HelpPage), findsOneWidget);
    expect(find.text(const HelpStringsPt().heading), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('help-search')), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text(const HelpStringsPt().emptyTitle), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('settings opens About with the native version and licenses', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);
    await tester.tap(find.byTooltip(const DeviceStringsPt().settings));
    await tester.pumpAndSettle();

    // The data group pushes "Sobre" below the fold of the test viewport.
    await tester.ensureVisible(find.text(const SettingsStringsPt().about));
    await tester.pumpAndSettle();
    await tester.tap(find.text(const SettingsStringsPt().about));
    await tester.pumpAndSettle();
    expect(find.byType(AboutPage), findsOneWidget);
    expect(find.text('Spectra v1.0.0'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(const AboutStringsPt().licenses),
      200,
    );
    await tester.tap(find.text(const AboutStringsPt().licenses));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);

    // The license page is on top: its back button is the last one.
    await tester.tap(find.byTooltip('Voltar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('the network tab asks for location, then for phone', (
    tester,
  ) async {
    await _start(tester);
    await _leaveSplash(tester);
    await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-3')));
    await tester.pumpAndSettle();
    const pt = DeviceStringsPt();
    expect(find.text(pt.locationNoticeTitle), findsNothing);

    await tester.tap(find.text(pt.tabNetwork));
    await tester.pumpAndSettle();
    expect(find.text(pt.locationNoticeTitle), findsOneWidget);

    await tester.tap(find.text(pt.permissionNotNow));
    await tester.pumpAndSettle();
    expect(find.text(pt.locationNoticeTitle), findsNothing);
    expect(find.text(pt.phoneNoticeTitle), findsOneWidget);

    await tester.tap(find.text(pt.permissionNotNow));
    await tester.pumpAndSettle();
    expect(find.text(pt.phoneNoticeTitle), findsNothing);
  });

  group('device tests', () {
    // The fake channel has no `tests` section, so only the Flutter-only
    // tests are available: display, touchscreen and multitouch (as on iOS).

    testWidgets('Sistema › Testes shows the tests list', (tester) async {
      await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);
      expect(find.byType(TestsListPage), findsOneWidget);
      expect(
        find.byKey(TestsListPage.rowKey(DeviceTest.display)),
        findsOneWidget,
      );
    });

    testWidgets('a row opens its test without the bottom bar; closing it '
        'returns to the list on the same tab', (tester) async {
      _usePlaceholders([DeviceTest.display]);
      final router = await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);

      await tester.tap(find.byKey(TestsListPage.rowKey(DeviceTest.display)));
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.deviceTest(DeviceTest.display.slug));
      expect(find.text('placeholder tela'), findsOneWidget);
      expect(find.byType(AppBottomNav), findsNothing);

      await tester.tap(find.byKey(TestHeader.closeKey));
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.system);
      expect(find.byType(TestsListPage), findsOneWidget);
      expect(find.byType(AppBottomNav), findsOneWidget);
    });

    testWidgets('Android back leaves the test for the list', (tester) async {
      _usePlaceholders([DeviceTest.display]);
      await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);
      await tester.tap(find.byKey(TestsListPage.rowKey(DeviceTest.display)));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TestScaffold), findsNothing);
      expect(find.byType(TestsListPage), findsOneWidget);
    });

    testWidgets('the home shortcut opens Sistema on Testes, every time', (
      tester,
    ) async {
      await _start(tester);
      await _leaveSplash(tester);
      final card = find.byType(TestsShortcutCard);
      final network = find.text(const DeviceStringsPt().tabNetwork);

      for (var i = 0; i < 2; i++) {
        // Leave Sistema on another tab, so a stale tab would show.
        await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-3')));
        await tester.pumpAndSettle();
        // The pills scroll sideways, and Testes (the last) leaves Rede
        // behind the left edge.
        await tester.ensureVisible(network);
        await tester.pumpAndSettle();
        await tester.tap(network);
        await tester.pumpAndSettle();
        expect(find.byType(TestsListPage), findsNothing);
        // The Rede tab asks for permissions on its own; not now.
        final notNow = find.text(const DeviceStringsPt().permissionNotNow);
        while (notNow.evaluate().isNotEmpty) {
          await tester.tap(notNow.first);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.byKey(const ValueKey('bottom-nav-tab-0')));
        await tester.pumpAndSettle();
        // The list builds the card only near the end; then bring it fully
        // above the bottom bar.
        await tester.scrollUntilVisible(
          card,
          200,
          scrollable: find
              .descendant(
                of: find.byType(OverviewPage),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.byType(SystemPage), findsOneWidget);
        expect(find.byType(TestsListPage), findsOneWidget);
      }
    });

    testWidgets('"Testar tudo" opens the first available test', (tester) async {
      _usePlaceholders(DeviceTest.values);
      final router = await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);

      await tester.tap(find.text(const DeviceTestsStringsPt().testAll));
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.deviceTest(DeviceTest.display.slug));
      expect(find.text('placeholder tela'), findsOneWidget);
    });

    testWidgets('"Pular" chains the available tests only, then the list', (
      tester,
    ) async {
      _usePlaceholders(DeviceTest.values);
      final router = await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);
      await tester.tap(find.text(const DeviceTestsStringsPt().testAll));
      await tester.pumpAndSettle();

      final seen = <String>[_path(router)];
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text(const DeviceTestsStringsPt().skip));
        await tester.pumpAndSettle();
        seen.add(_path(router));
      }
      expect(seen, [
        AppRoutes.deviceTest(DeviceTest.display.slug),
        AppRoutes.deviceTest(DeviceTest.touchscreen.slug),
        AppRoutes.deviceTest(DeviceTest.multitouch.slug),
        AppRoutes.system,
      ]);
      expect(find.byType(TestsListPage), findsOneWidget);
      // Each next test replaced the one before: nothing is left to go
      // back to above the list.
      expect(find.byType(TestScaffold), findsNothing);
      expect(router.canPop(), isFalse);
    });

    for (final (name, slug) in [
      ('an unknown slug', 'xyz'),
      ('an unavailable test', DeviceTest.flashlight.slug),
      ('a test with no screen yet', DeviceTest.touchscreen.slug),
    ]) {
      // A typed link is a `go`; a push of it must not open the test either.
      for (final push in [false, true]) {
        testWidgets('${push ? 'pushing' : 'going to'} $name lands on the '
            'list', (tester) async {
          // Every test but touchscreen has a screen, the unavailable
          // flashlight included: availability alone keeps it closed.
          _usePlaceholders(
            DeviceTest.values.where((t) => t != DeviceTest.touchscreen),
          );
          _withoutScreens([DeviceTest.touchscreen]);
          final router = await _start(tester);
          await _leaveSplash(tester);
          await _openTestsTab(tester);

          final location = AppRoutes.deviceTest(slug);
          if (push) {
            unawaited(router.push(location));
          } else {
            router.go(location);
          }
          await tester.pumpAndSettle();
          expect(_path(router), AppRoutes.system);
          expect(find.byType(TestScaffold), findsNothing);
          expect(find.byType(TestsListPage), findsOneWidget);
          expect(find.byType(AppBottomNav), findsOneWidget);
        });
      }
    }

    testWidgets('"Pular" goes to the list when the next test has no screen', (
      tester,
    ) async {
      _usePlaceholders([DeviceTest.display]);
      _withoutScreens([DeviceTest.touchscreen]);
      final router = await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);
      await tester.tap(find.text(const DeviceTestsStringsPt().testAll));
      await tester.pumpAndSettle();

      await tester.tap(find.text(const DeviceTestsStringsPt().skip));
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.system);
      expect(find.byType(TestScaffold), findsNothing);
      expect(find.byType(TestsListPage), findsOneWidget);
      expect(router.canPop(), isFalse);
    });

    testWidgets('a row without a screen yet opens nothing', (tester) async {
      _withoutScreens([DeviceTest.display]);
      final router = await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);

      await tester.tap(find.byKey(TestsListPage.rowKey(DeviceTest.display)));
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.system);
      expect(router.canPop(), isFalse);
    });

    testWidgets('the screen tests open their own pages, in order', (
      tester,
    ) async {
      final router = await _start(tester);
      await _leaveSplash(tester);
      await _openTestsTab(tester);
      await tester.tap(find.text(const DeviceTestsStringsPt().testAll));
      await tester.pumpAndSettle();
      expect(find.byType(DisplayTestPage), findsOneWidget);

      await tester.tap(find.text(const DeviceTestsStringsPt().skip));
      await tester.pumpAndSettle();
      expect(find.byType(TouchscreenTestPage), findsOneWidget);

      await tester.tap(find.text(const DeviceTestsStringsPt().skip));
      await tester.pumpAndSettle();
      expect(find.byType(MultitouchTestPage), findsOneWidget);
      // The fake channel reports no touch limit.
      expect(find.textContaining('Mínimo 2'), findsOneWidget);

      await tester.tap(find.text(const DeviceTestsStringsPt().skip));
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.system);
      expect(find.byType(TestsListPage), findsOneWidget);
    });
  });
}

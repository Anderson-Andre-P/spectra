import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show LicensePage;
import 'package:go_router/go_router.dart';
import 'package:spectra/app/app.dart';
import 'package:spectra/app/navigation/app_router.dart';
import 'package:spectra/app/navigation/app_routes.dart';
import 'package:spectra/core/di/injection_container.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/widgets/app_bottom_nav.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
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
import 'package:spectra/features/device/presentation/pages/overview_page.dart';
import 'package:spectra/features/device/presentation/pages/sensors_page.dart';
import 'package:spectra/features/device/presentation/pages/system_page.dart';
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
    // The battery reading reached the dashboard and its chart.
    final battery = tester.widget<AppChartCard>(
      find.byWidgetPredicate(
        (w) => w is AppChartCard && w.title == const DeviceStringsPt().battery,
      ),
    );
    expect(battery.value, '82');
    expect(battery.unit, '%');
    expect(battery.collectingLabel, const DashboardStringsPt().collecting);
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

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is AppChartCard && w.title == const DeviceStringsPt().cpu,
      ),
    );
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

    await tester.tap(find.text(const DeviceStringsPt().cpu));
    await tester.pumpAndSettle();
    expect(find.byType(CpuPage), findsOneWidget);
    expect(find.text('Tensor G3'), findsWidgets);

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
}

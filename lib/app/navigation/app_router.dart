import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show showLicensePage;

import '../../core/constants/contact.dart';
import '../../core/di/injection_container.dart';
import '../../core/error/result.dart';
import '../../core/usecase/usecase.dart';
import '../../core/platform/external_links.dart';
import '../../core/widgets/app_visibility_listener.dart';
import '../../features/device/application/dashboard_bloc.dart';
import '../../features/device/application/permission_bloc.dart';
import '../../features/device/application/section_bloc.dart';
import '../../features/device/application/sensors_bloc.dart';
import '../../features/device/application/tab_bloc.dart';
import '../../features/device/device_feature.dart';
import '../../features/device/domain/entities/battery_info.dart';
import '../../features/device/domain/entities/camera_info.dart';
import '../../features/device/domain/entities/cpu_info.dart';
import '../../features/device/domain/entities/device_info.dart';
import '../../features/device/domain/entities/device_overview.dart';
import '../../features/device/domain/entities/display_info.dart';
import '../../features/device/domain/entities/gpu_info.dart';
import '../../features/device/domain/entities/installed_app.dart';
import '../../features/device/domain/entities/memory_info.dart';
import '../../features/device/domain/entities/network_info.dart';
import '../../features/device/domain/entities/storage_info.dart';
import '../../features/device/domain/entities/system_info.dart';
import '../../features/device/domain/entities/thermal_info.dart';
import '../../features/device/domain/entities/wireless_info.dart';
import '../../features/device/presentation/pages/battery_page.dart';
import '../../features/device/presentation/pages/camera_page.dart';
import '../../features/device/presentation/pages/cpu_cores_page.dart';
import '../../features/device/presentation/pages/cpu_page.dart';
import '../../features/device/presentation/pages/display_page.dart';
import '../../features/device/presentation/pages/gpu_page.dart';
import '../../features/device/presentation/pages/hardware_page.dart';
import '../../features/device/presentation/pages/memory_page.dart';
import '../../features/device/presentation/pages/overview_page.dart';
import '../../features/device/presentation/widgets/dashboard_motion_tile.dart';
import '../../features/device/presentation/widgets/dashboard_network_tile.dart';
import '../../features/device/presentation/widgets/hardware_sensors_tile.dart';
import '../../features/device/presentation/pages/sensors_page.dart';
import '../../features/device/presentation/widgets/steps_permission_gate.dart';
import '../../features/device/presentation/pages/storage_page.dart';
import '../../features/device/presentation/pages/system_page.dart';
import '../../features/device/presentation/pages/thermal_page.dart';
import '../../features/device/presentation/widgets/notification_notice.dart';
import '../../features/device_tests/application/tests_list_bloc.dart';
import '../../features/device_tests/domain/entities/device_test.dart';
import '../../features/device_tests/domain/usecases/read_tests_overview.dart';
import '../../features/device_tests/presentation/pages/tests_list_page.dart';
import '../../features/device_tests/presentation/widgets/tests_shortcut_card.dart';
import '../../features/home/presentation/pages/home_shell.dart';
import '../../features/settings/application/about_bloc.dart';
import '../../features/settings/application/background_history_bloc.dart';
import '../../features/settings/application/help_bloc.dart';
import '../../features/settings/presentation/about_strings.dart';
import '../../features/settings/presentation/help_strings.dart';
import '../../features/settings/presentation/pages/about_page.dart';
import '../../features/settings/presentation/pages/help_page.dart';
import '../../features/settings/presentation/pages/privacy_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/terms_page.dart';
import '../../features/settings/domain/usecases/read_app_info.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';
import 'device_test_pages.dart';

abstract final class AppRouter {
  /// Builds the app router: splash first, then the four tabs. The splash is
  /// left with `go`, so "back" never returns to it.
  static GoRouter create() => GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) =>
            SplashPage(onDone: () => context.go(AppRoutes.home)),
      ),
      StatefulShellRoute.indexedStack(
        // One overview bloc feeds the home and the hardware list, and each
        // of its readings feeds the dashboard; the shell pauses it with the
        // app, since the tabs share it.
        builder: (context, state, shell) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  sl<SectionBloc<DeviceOverview>>()
                    ..add(const SectionStarted()),
            ),
            // Not lazy: the history starts with the app, not with the chart.
            BlocProvider(
              lazy: false,
              create: (_) => sl<DashboardBloc>()..add(const DashboardStarted()),
            ),
            // The Sistema tabs: one for the app run, so the selected tab
            // survives leaving Sistema (and opening a test over it).
            BlocProvider(create: (_) => sl<TabBloc>()),
            // The tests list, kept current as test screens save results;
            // read the first time Sistema › Testes (or a shortcut) shows it.
            BlocProvider(
              create: (_) => sl<TestsListBloc>()..add(const TestsListStarted()),
            ),
          ],
          child: Builder(
            builder: (context) =>
                BlocListener<
                  SectionBloc<DeviceOverview>,
                  SectionState<DeviceOverview>
                >(
                  listenWhen: (before, now) =>
                      !identical(before.data, now.data),
                  listener: (context, state) {
                    if (state.data case final overview?) {
                      context.read<DashboardBloc>().add(
                        DashboardReadingAdded(overview),
                      );
                    }
                  },
                  child: AppVisibilityListener(
                    onVisibilityChanged: (visible) {
                      context.read<SectionBloc<DeviceOverview>>().add(
                        visible
                            ? const SectionResumed()
                            : const SectionPaused(),
                      );
                      // Back from the background: add what was stored.
                      if (visible) {
                        context.read<DashboardBloc>().add(
                          const DashboardResumed(),
                        );
                      }
                    },
                    child: HomeShell(
                      currentIndex: shell.currentIndex,
                      onTabSelected: (i) => shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      ),
                      child: shell,
                    ),
                  ),
                ),
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => _home(
                  OverviewPage(
                    onOpenSettings: () => context.push(AppRoutes.settings),
                    onOpen: (part) => context.push(_hardwareRoute(part)),
                    networkTile: BlocProvider(
                      create: (_) =>
                          sl<SectionBloc<NetworkInfo>>()
                            ..add(const SectionStarted()),
                      child: DashboardNetworkTile(
                        onTap: () {
                          context.read<TabBloc>().add(
                            TabSelected(SystemTab.network.index),
                          );
                          context.go(AppRoutes.system);
                        },
                      ),
                    ),
                    motionTile: BlocProvider(
                      create: (_) =>
                          sl<SensorsBloc>()..add(const SensorsStarted()),
                      child: DashboardMotionTile(
                        onTap: () => context.go(AppRoutes.sensors),
                      ),
                    ),
                    testsShortcut: TestsShortcutCard(
                      onTap: () {
                        context.read<TabBloc>().add(
                          TabSelected(SystemTab.tests.index),
                        );
                        context.go(AppRoutes.system);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.hardware,
                builder: (context, state) => HardwarePage(
                  onOpen: (part) => context.push(_hardwareRoute(part)),
                  sensorsTile: BlocProvider(
                    create: (_) =>
                        sl<SensorsBloc>()..add(const SensorsStarted()),
                    child: HardwareSensorsTile(
                      onTap: () => context.go(AppRoutes.sensors),
                    ),
                  ),
                ),
                routes: _hardwareRoutes,
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sensors,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<SensorsBloc>()..add(const SensorsStarted()),
                  child: StepsPermissionGate(
                    create: () =>
                        sl<PermissionBloc>(instanceName: activityPermissions)
                          ..add(const PermissionsTabShown()),
                    child: const SensorsPage(),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.system,
                builder: (context, state) => SystemPage(
                  provide: _provideSystemTab,
                  testsTab: (context) => TestsListPage(
                    onOpen: (test) => openTest(context, test),
                    onTestAll: (test) => openTest(context, test),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // Outside the shell, so the bottom bar is hidden. Only an available
      // test with a screen opens; a link to anything else (an unknown slug,
      // a test this phone cannot run, one without a screen yet) lands on the
      // list.
      GoRoute(
        path: AppRoutes.deviceTestPattern,
        redirect: (context, state) async =>
            await _canOpenTest(state) ? null : AppRoutes.system,
        builder: (context, state) {
          final test = _deviceTest(state);
          final page = test == null ? null : deviceTestPages[test];
          // The redirect lets only a test with a screen reach here.
          return test == null || page == null
              ? const SizedBox.shrink()
              : page(context, test);
        },
      ),
      // Outside the shell, so the bottom bar is hidden.
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => BlocProvider(
          // Reads the switch as Settings opens; the page re-reads it when
          // the app comes back.
          create: (_) =>
              sl<BackgroundHistoryBloc>()
                ..add(const BackgroundHistoryRefreshed()),
          child: SettingsPage(
            onBack: context.pop,
            onOpenHelp: () => context.push(AppRoutes.help),
            onOpenTerms: () => context.push(AppRoutes.terms),
            onOpenPrivacy: () => context.push(AppRoutes.privacy),
            onOpenAbout: () => context.push(AppRoutes.about),
            // Only Android has the history service.
            showBackgroundHistory:
                defaultTargetPlatform == TargetPlatform.android,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) => BlocProvider(
          create: (_) => HelpBloc(HelpStrings.of(context).faq),
          child: HelpPage(
            onBack: context.pop,
            onEmail: () => sl<ExternalLinks>().email(
              Contact.email,
              subject: Contact.emailSubject,
            ),
            onOpenSite: () => sl<ExternalLinks>().open(Contact.site),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => BlocProvider(
          create: (_) =>
              AboutBloc(sl<ReadAppInfo>())..add(const AboutStarted()),
          child: AboutPage(
            onBack: context.pop,
            onOpenLicenses: () => showLicensePage(
              context: context,
              applicationName: AboutStrings.appName,
            ),
            onOpenLinkedIn: () => sl<ExternalLinks>().open(Contact.site),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => TermsPage(
          onBack: context.pop,
          onOpenHelp: () => context.push(AppRoutes.help),
        ),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => PrivacyPage(
          onBack: context.pop,
          onOpenHelp: () => context.push(AppRoutes.help),
        ),
      ),
    ],
  );
}

/// The Home, with the notification notice on Android: the history
/// service shows a notification while it records.
Widget _home(Widget page) {
  if (defaultTargetPlatform != TargetPlatform.android) return page;
  return BlocProvider(
    create: (_) =>
        sl<PermissionBloc>(instanceName: dashboardPermissions)
          ..add(const PermissionsTabShown()),
    child: NotificationNotice(child: page),
  );
}

String _hardwareRoute(HardwarePart part) => switch (part) {
  HardwarePart.cpu => AppRoutes.cpu,
  HardwarePart.gpu => AppRoutes.gpu,
  HardwarePart.memory => AppRoutes.memory,
  HardwarePart.storage => AppRoutes.storage,
  HardwarePart.battery => AppRoutes.battery,
  HardwarePart.display => AppRoutes.display,
  HardwarePart.camera => AppRoutes.camera,
  HardwarePart.thermal => AppRoutes.thermal,
};

/// A page that reads one section: the bloc is created with the route and
/// closed when it is popped.
Widget _section<T>(Widget page) => BlocProvider(
  create: (_) => sl<SectionBloc<T>>()..add(const SectionStarted()),
  child: page,
);

/// Paths are relative to [AppRoutes.hardware].
final _hardwareRoutes = <RouteBase>[
  GoRoute(
    path: 'cpu',
    builder: (context, state) => _section<CpuInfo>(
      CpuPage(
        onBack: context.pop,
        onOpenCores: () => context.push(AppRoutes.cpuCores),
      ),
    ),
    routes: [
      GoRoute(
        path: 'nucleos',
        builder: (context, state) =>
            _section<CpuInfo>(CpuCoresPage(onBack: context.pop)),
      ),
    ],
  ),
  GoRoute(
    path: 'gpu',
    builder: (context, state) =>
        _section<GpuInfo>(GpuPage(onBack: context.pop)),
  ),
  GoRoute(
    path: 'memoria',
    builder: (context, state) =>
        _section<MemoryInfo>(MemoryPage(onBack: context.pop)),
  ),
  GoRoute(
    path: 'armazenamento',
    builder: (context, state) =>
        _section<StorageInfo>(StoragePage(onBack: context.pop)),
  ),
  GoRoute(
    path: 'bateria',
    builder: (context, state) =>
        _section<BatteryInfo>(BatteryPage(onBack: context.pop)),
  ),
  GoRoute(
    path: 'tela',
    builder: (context, state) =>
        _section<DisplayInfo>(DisplayPage(onBack: context.pop)),
  ),
  GoRoute(
    path: 'camera',
    builder: (context, state) =>
        _section<CameraInfo>(CameraPage(onBack: context.pop)),
  ),
  GoRoute(
    path: 'termico',
    builder: (context, state) =>
        _section<ThermalInfo>(ThermalPage(onBack: context.pop)),
  ),
];

/// The bloc each system tab reads, created when the tab is shown.
Widget _provideSystemTab(SystemTab tab, Widget child) => switch (tab) {
  SystemTab.system => _section<SystemInfo>(child),
  SystemTab.device => _section<DeviceInfo>(child),
  SystemTab.network => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<SectionBloc<NetworkInfo>>()..add(const SectionStarted()),
      ),
      BlocProvider(
        create: (_) => sl<PermissionBloc>()..add(const PermissionsTabShown()),
      ),
    ],
    child: child,
  ),
  SystemTab.wireless => _section<WirelessInfo>(child),
  SystemTab.apps => _section<List<InstalledApp>>(child),
  // The tests list reads the shell's [TestsListBloc].
  SystemTab.tests => child,
};

DeviceTest? _deviceTest(GoRouterState state) =>
    DeviceTest.fromSlug(state.pathParameters['test'] ?? '');

/// True when the test of [state] exists, has a screen and this phone can
/// run it. Reads the overview itself: the shell's [TestsListBloc] is not
/// above the router, and a link may come before the list was ever shown
/// (the capabilities are read once per run, so this is a cheap read). A
/// failed read keeps the test closed.
Future<bool> _canOpenTest(GoRouterState state) async {
  final test = _deviceTest(state);
  if (test == null || !deviceTestPages.containsKey(test)) return false;
  return switch (await sl<ReadTestsOverview>()(const NoParams())) {
    Success(:final value) => value.capabilities.isAvailable(test),
    ResultFailure() => false,
  };
}

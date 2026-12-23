import 'dart:async';

import 'package:bloc_test/bloc_test.dart' show MockBloc;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/widgets/app_permission_dialog.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/network_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/network_tab.dart';

import 'package:spectra/core/l10n/app_language.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

class _MockPermissionBloc extends MockBloc<PermissionEvent, PermissionsState>
    implements PermissionBloc {}

class _CountingRead implements UseCase<NetworkInfo, NoParams> {
  _CountingRead(this.data);

  final NetworkInfo data;
  int reads = 0;

  @override
  Future<Result<NetworkInfo>> call(NoParams params) async {
    reads++;
    return Success(data);
  }
}

/// A [PermissionBloc] with nothing to say, for tests of other behaviour.
Widget _withPermissions(Widget child) => BlocProvider<PermissionBloc>(
  create: (_) => _permissionsIn(const PermissionsState()),
  child: child,
);

const _wifiNoName = NetworkInfo(
  isOnline: true,
  wifi: WifiLink(ssid: null),
  cellular: CellularLink(carrier: 'T-Mobile'),
);

const _denied = PermissionStatus(state: PermissionState.denied);
const _forever = PermissionStatus(state: PermissionState.permanentlyDenied);
const _granted = PermissionStatus(state: PermissionState.granted);

Widget _same(Widget tab) => tab;

/// Pumps the tab over [info] and the mocked [permissions].
Future<_CountingRead> _pumpTab(
  WidgetTester tester,
  _MockPermissionBloc permissions,
  NetworkInfo info, {
  bool dark = false,
  Widget Function(Widget tab) wrap = _same,
}) async {
  final read = _CountingRead(info);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SectionBloc<NetworkInfo>>(
            create: (_) =>
                SectionBloc<NetworkInfo>(read)..add(const SectionStarted()),
          ),
          BlocProvider<PermissionBloc>(create: (_) => permissions),
        ],
        child: wrap(const Scaffold(body: NetworkTab())),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return read;
}

_MockPermissionBloc _permissionsIn(
  PermissionsState initial, [
  Stream<PermissionsState>? states,
]) {
  final bloc = _MockPermissionBloc();
  when(() => bloc.state).thenReturn(initial);
  when(() => bloc.stream).thenAnswer(
    (_) => (states ?? const Stream<PermissionsState>.empty()).map((state) {
      when(() => bloc.state).thenReturn(state);
      return state;
    }),
  );
  return bloc;
}

Finder _inDialog(String text) => find.descendant(
  of: find.byType(AppPermissionDialog),
  matching: find.text(text),
);

/// The events have no equality: check the one event added, by type.
void _expectAdded<E extends PermissionEvent>(
  _MockPermissionBloc bloc,
  AppPermission permission,
) {
  final added = verify(() => bloc.add(captureAny())).captured;
  expect(added, hasLength(1));
  final event = added.single;
  expect(event, isA<E>());
  expect(switch (event) {
    PermissionAllowed(:final permission) => permission,
    PermissionNotNow(:final permission) => permission,
    PermissionSettingsOpened(:final permission) => permission,
    _ => null,
  }, permission);
}

void main() {
  setUpAll(() => registerFallbackValue(const PermissionsRechecked()));

  test('words the signal and the wifi standard', () {
    expect(
      NetworkTab.signalLabel(const DeviceStringsPt(), 3),
      const DeviceStringsPt().signalExcellent,
    );
    expect(
      NetworkTab.signalLabel(const DeviceStringsPt(), 0),
      const DeviceStringsPt().signalPoor,
    );
    expect(
      NetworkTab.signalLabel(const DeviceStringsPt(), null),
      DeviceStrings.unavailable,
    );
    expect(NetworkTab.standardLabel('wifi7'), 'Wi-Fi 7 (802.11be)');
    expect(NetworkTab.standardLabel('x'), DeviceStrings.unavailable);
  });

  testBothThemes('shows the wifi link and the mobile network', (
    tester,
    dark,
  ) async {
    await pumpSection<NetworkInfo>(
      tester,
      const NetworkInfo(
        isOnline: true,
        wifi: WifiLink(
          ssid: 'Home 5G',
          rssiDbm: -52,
          linkSpeedMbps: 866,
          frequencyMhz: 5180,
          channel: 36,
          standard: 'wifi7',
          localIp: '192.168.0.24',
          ipv6: 'fe80::1',
          gateway: '192.168.0.1',
        ),
        cellular: CellularLink(carrier: 'T-Mobile', technology: '5g'),
      ),
      _withPermissions(const Scaffold(body: NetworkTab())),
      dark: dark,
    );
    expect(find.text('Home 5G'), findsOneWidget);
    expect(find.text('-52 dBm'), findsOneWidget);
    expect(find.text('Canal 36 · Excelente'), findsOneWidget);
    expect(find.text('Wi-Fi 7'), findsOneWidget);
    expect(find.text('866 Mbps'), findsOneWidget);
    expect(find.text('5 GHz'), findsOneWidget);
    expect(find.text('192.168.0.24'), findsOneWidget);
    expect(find.text('T-Mobile · 5G'), findsOneWidget);
    expect(find.text('fe80::1'), findsOneWidget);
    expect(find.text('192.168.0.1'), findsOneWidget);
  });

  testBothThemes('says so when there is no wifi', (tester, dark) async {
    await pumpSection<NetworkInfo>(
      tester,
      const NetworkInfo(isOnline: false),
      _withPermissions(const Scaffold(body: NetworkTab())),
      dark: dark,
    );
    expect(find.text(const DeviceStringsPt().notConnected), findsOneWidget);
  });

  const pt = DeviceStringsPt();

  testWidgets('shows the notice once and allows through the bloc', (
    tester,
  ) async {
    final states = StreamController<PermissionsState>.broadcast();
    addTearDown(() {
      unawaited(states.close());
    });
    final bloc = _permissionsIn(const PermissionsState(), states.stream);
    await _pumpTab(tester, bloc, _wifiNoName);
    expect(find.text(pt.locationNoticeTitle), findsNothing);

    states.add(
      const PermissionsState(notice: AppPermission.location, noticeId: 1),
    );
    await tester.pumpAndSettle();
    expect(find.text(pt.locationNoticeTitle), findsOneWidget);

    // Same notice id again (another field changed): not reopened.
    states.add(
      const PermissionsState(
        notice: AppPermission.location,
        noticeId: 1,
        statuses: {AppPermission.location: _denied},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(pt.locationNoticeTitle), findsOneWidget);

    await tester.tap(_inDialog(pt.permissionAllow));
    await tester.pumpAndSettle();
    expect(find.text(pt.locationNoticeTitle), findsNothing);
    _expectAdded<PermissionAllowed>(bloc, AppPermission.location);
  });

  testWidgets('"not now" declines the permission', (tester) async {
    final states = StreamController<PermissionsState>.broadcast();
    addTearDown(() {
      unawaited(states.close());
    });
    final bloc = _permissionsIn(const PermissionsState(), states.stream);
    await _pumpTab(tester, bloc, _wifiNoName);

    states.add(
      const PermissionsState(notice: AppPermission.phone, noticeId: 1),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(pt.permissionNotNow));
    await tester.pumpAndSettle();
    _expectAdded<PermissionNotNow>(bloc, AppPermission.phone);
  });

  testWidgets('a permanently denied notice opens the settings', (tester) async {
    final states = StreamController<PermissionsState>.broadcast();
    addTearDown(() {
      unawaited(states.close());
    });
    final bloc = _permissionsIn(const PermissionsState(), states.stream);
    await _pumpTab(tester, bloc, _wifiNoName);

    states.add(
      const PermissionsState(
        notice: AppPermission.location,
        noticeId: 1,
        statuses: {AppPermission.location: _forever},
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(_inDialog(pt.permissionOpenSettings));
    await tester.pumpAndSettle();
    _expectAdded<PermissionSettingsOpened>(bloc, AppPermission.location);
  });

  testWidgets('a granted permission reads the network again', (tester) async {
    final states = StreamController<PermissionsState>.broadcast();
    addTearDown(() {
      unawaited(states.close());
    });
    final bloc = _permissionsIn(const PermissionsState(), states.stream);
    final read = await _pumpTab(tester, bloc, _wifiNoName);
    final before = read.reads;

    states.add(const PermissionsState(justGranted: true));
    await tester.pumpAndSettle();
    expect(read.reads, greaterThan(before));
  });

  testBothThemes('the wifi name row offers the fix that fits', (
    tester,
    dark,
  ) async {
    final bloc = _permissionsIn(
      const PermissionsState(
        statuses: {
          AppPermission.location: _denied,
          AppPermission.phone: _granted,
        },
      ),
    );
    await _pumpTab(tester, bloc, _wifiNoName, dark: dark);
    await tester.tap(find.text(pt.permissionAllow));
    _expectAdded<PermissionAllowed>(bloc, AppPermission.location);
  });

  testWidgets('permanently denied location says "Abrir configurações"', (
    tester,
  ) async {
    final bloc = _permissionsIn(
      const PermissionsState(statuses: {AppPermission.location: _forever}),
    );
    await _pumpTab(tester, bloc, _wifiNoName);
    await tester.tap(find.text(pt.permissionOpenSettings));
    _expectAdded<PermissionSettingsOpened>(bloc, AppPermission.location);
  });

  testWidgets('location granted but off says "Ativar localização"', (
    tester,
  ) async {
    final bloc = _permissionsIn(
      const PermissionsState(
        statuses: {
          AppPermission.location: PermissionStatus(
            state: PermissionState.granted,
            serviceOn: false,
          ),
        },
      ),
    );
    await _pumpTab(tester, bloc, _wifiNoName);
    expect(find.text(pt.enableLocation), findsOneWidget);
    expect(find.text(pt.permissionAllow), findsNothing);
  });

  testWidgets('the mobile technology row asks for the phone permission', (
    tester,
  ) async {
    final bloc = _permissionsIn(
      const PermissionsState(
        statuses: {
          AppPermission.location: _granted,
          AppPermission.phone: _denied,
        },
      ),
    );
    await _pumpTab(tester, bloc, _wifiNoName);
    await tester.tap(find.text(pt.permissionAllow));
    _expectAdded<PermissionAllowed>(bloc, AppPermission.phone);
  });

  testWidgets('no action once both permissions are granted', (tester) async {
    final bloc = _permissionsIn(
      const PermissionsState(
        statuses: {
          AppPermission.location: _granted,
          AppPermission.phone: _granted,
        },
      ),
    );
    await _pumpTab(tester, bloc, _wifiNoName);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('a dismissed notice counts as "not now"', (tester) async {
    final states = StreamController<PermissionsState>.broadcast();
    addTearDown(() {
      unawaited(states.close());
    });
    final bloc = _permissionsIn(const PermissionsState(), states.stream);
    await _pumpTab(tester, bloc, _wifiNoName);

    states.add(
      const PermissionsState(notice: AppPermission.phone, noticeId: 1),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.byType(AppPermissionDialog), findsNothing);
    _expectAdded<PermissionNotNow>(bloc, AppPermission.phone);
  });

  testWidgets('"Ativar localização" opens the location settings', (
    tester,
  ) async {
    final bloc = _permissionsIn(
      const PermissionsState(
        statuses: {
          AppPermission.location: PermissionStatus(
            state: PermissionState.granted,
            serviceOn: false,
          ),
        },
      ),
    );
    await _pumpTab(tester, bloc, _wifiNoName);
    await tester.tap(find.text(pt.enableLocation));
    _expectAdded<PermissionSettingsOpened>(bloc, AppPermission.location);
  });

  testWidgets('holds a notice while the tab is hidden, shows it when seen', (
    tester,
  ) async {
    final states = StreamController<PermissionsState>.broadcast();
    addTearDown(() {
      unawaited(states.close());
    });
    final shown = ValueNotifier(false);
    addTearDown(shown.dispose);
    final bloc = _permissionsIn(const PermissionsState(), states.stream);
    await _pumpTab(
      tester,
      bloc,
      _wifiNoName,
      wrap: (tab) => ValueListenableBuilder<bool>(
        valueListenable: shown,
        builder: (_, on, child) => TickerMode(enabled: on, child: child!),
        child: tab,
      ),
    );

    states.add(
      const PermissionsState(notice: AppPermission.location, noticeId: 1),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppPermissionDialog), findsNothing);

    shown.value = true;
    await tester.pumpAndSettle();
    expect(find.text(pt.locationNoticeTitle), findsOneWidget);
  });

  testWidgets('row actions say what they are for to a screen reader', (
    tester,
  ) async {
    final bloc = _permissionsIn(
      const PermissionsState(
        statuses: {
          AppPermission.location: _denied,
          AppPermission.phone: _denied,
        },
      ),
    );
    await _pumpTab(tester, bloc, _wifiNoName);
    expect(
      find.bySemanticsLabel(RegExp(pt.allowLocationForName)),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp(pt.allowPhoneForType)), findsOneWidget);
  });
}

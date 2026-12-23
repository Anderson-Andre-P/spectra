import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/permission_notice_listener.dart';

import '../../../helpers/pump_app.dart';

class _MockPermissions extends MockBloc<PermissionEvent, PermissionsState>
    implements PermissionBloc {}

const _pt = DeviceStringsPt();

PermissionsState _offered(AppPermission p, {bool forever = false}) =>
    PermissionsState(
      statuses: {
        p: PermissionStatus(
          state: forever
              ? PermissionState.permanentlyDenied
              : PermissionState.denied,
        ),
      },
      notice: p,
      noticeId: 1,
    );

Future<_MockPermissions> _pump(
  WidgetTester tester,
  bool dark,
  PermissionsState offered,
) async {
  final bloc = _MockPermissions();
  final states = StreamController<PermissionsState>();
  addTearDown(states.close);
  whenListen(bloc, states.stream, initialState: const PermissionsState());
  await pumpApp(
    tester,
    BlocProvider<PermissionBloc>(
      create: (_) => bloc,
      child: const PermissionNoticeListener(child: Text('home')),
    ),
    dark: dark,
  );
  states.add(offered);
  await tester.pumpAndSettle();
  return bloc;
}

void main() {
  setUpAll(() => registerFallbackValue(const PermissionsRechecked()));

  testBothThemes('shows the microphone copy of frame 55', (tester, dark) async {
    await _pump(tester, dark, _offered(AppPermission.microphone));
    expect(find.text('Permitir microfone'), findsOneWidget);
    expect(
      find.text(
        'Para testar o microfone, o Spectra grava 3 segundos e toca de volta. '
        'A gravação fica só na memória e não é salva nem enviada.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.mic), findsOneWidget);
  });

  testBothThemes('shows the location copy', (tester, dark) async {
    await _pump(tester, dark, _offered(AppPermission.location));
    expect(find.text(_pt.locationNoticeTitle), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
  });

  testBothThemes('shows the activity copy', (tester, dark) async {
    await _pump(tester, dark, _offered(AppPermission.activity));
    expect(find.text(_pt.activityNoticeTitle), findsOneWidget);
    expect(find.text(_pt.activityNoticeBody), findsOneWidget);
    expect(find.byIcon(Icons.directions_walk_outlined), findsOneWidget);
  });

  testBothThemes('shows the phone copy', (tester, dark) async {
    await _pump(tester, dark, _offered(AppPermission.phone));
    expect(find.text(_pt.phoneNoticeTitle), findsOneWidget);
    expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
  });

  testBothThemes('Permitir asks the system', (tester, dark) async {
    final bloc = await _pump(tester, dark, _offered(AppPermission.microphone));
    await tester.tap(find.text(_pt.permissionAllow));
    await tester.pumpAndSettle();
    final events = verify(() => bloc.add(captureAny())).captured;
    expect(
      events.last,
      isA<PermissionAllowed>().having(
        (e) => e.permission,
        'permission',
        AppPermission.microphone,
      ),
    );
  });

  testBothThemes('Agora não is told to the bloc', (tester, dark) async {
    final bloc = await _pump(tester, dark, _offered(AppPermission.microphone));
    await tester.tap(find.text(_pt.permissionNotNow));
    await tester.pumpAndSettle();
    final events = verify(() => bloc.add(captureAny())).captured;
    expect(events.last, isA<PermissionNotNow>());
  });

  testBothThemes('permanently denied opens the settings', (tester, dark) async {
    final bloc = await _pump(
      tester,
      dark,
      _offered(AppPermission.microphone, forever: true),
    );
    await tester.tap(find.text(_pt.permissionOpenSettings));
    await tester.pumpAndSettle();
    final events = verify(() => bloc.add(captureAny())).captured;
    expect(events.last, isA<PermissionSettingsOpened>());
  });

  testBothThemes('rechecks the permissions when it is seen again', (
    tester,
    dark,
  ) async {
    final bloc = _MockPermissions();
    whenListen(
      bloc,
      const Stream<PermissionsState>.empty(),
      initialState: const PermissionsState(),
    );
    Widget tree({required bool seen}) => BlocProvider<PermissionBloc>(
      create: (_) => bloc,
      child: TickerMode(
        enabled: seen,
        child: const PermissionNoticeListener(child: Text('home')),
      ),
    );
    await pumpApp(tester, tree(seen: false), dark: dark);
    verifyNever(() => bloc.add(any()));
    await pumpApp(tester, tree(seen: true), dark: dark);
    await tester.pumpAndSettle();
    final events = verify(() => bloc.add(captureAny())).captured;
    expect(events.single, isA<PermissionsRechecked>());
  });
}

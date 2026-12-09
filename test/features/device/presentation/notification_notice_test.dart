import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/notification_notice.dart';

import '../../../helpers/pump_app.dart';

class _MockPermissions extends MockBloc<PermissionEvent, PermissionsState>
    implements PermissionBloc {}

const _pt = DeviceStringsPt();

const _offered = PermissionsState(
  statuses: {
    AppPermission.notification: PermissionStatus(state: PermissionState.denied),
  },
  notice: AppPermission.notification,
  noticeId: 1,
);

Future<_MockPermissions> _pump(WidgetTester tester, bool dark) async {
  final bloc = _MockPermissions();
  final states = StreamController<PermissionsState>();
  addTearDown(states.close);
  whenListen(bloc, states.stream, initialState: const PermissionsState());
  await pumpApp(
    tester,
    BlocProvider<PermissionBloc>(
      create: (_) => bloc,
      child: const NotificationNotice(child: Text('home')),
    ),
    dark: dark,
  );
  states.add(_offered);
  await tester.pumpAndSettle();
  return bloc;
}

void main() {
  setUpAll(() => registerFallbackValue(const PermissionsRechecked()));

  testBothThemes('shows the notification notice when the bloc offers it', (
    tester,
    dark,
  ) async {
    await _pump(tester, dark);
    expect(find.text(_pt.notificationNoticeTitle), findsOneWidget);
    expect(find.text(_pt.notificationNoticeBody), findsOneWidget);
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
  });

  testBothThemes('"not now" is told to the bloc', (tester, dark) async {
    final bloc = await _pump(tester, dark);
    await tester.tap(find.text(_pt.permissionNotNow));
    await tester.pumpAndSettle();
    expect(find.text(_pt.notificationNoticeTitle), findsNothing);
    final event = verify(() => bloc.add(captureAny())).captured.single;
    expect(
      event,
      isA<PermissionNotNow>().having(
        (e) => e.permission,
        'permission',
        AppPermission.notification,
      ),
    );
  });

  testBothThemes('allowing asks the system', (tester, dark) async {
    final bloc = await _pump(tester, dark);
    await tester.tap(find.text(_pt.permissionAllow));
    await tester.pumpAndSettle();
    final event = verify(() => bloc.add(captureAny())).captured.single;
    expect(event, isA<PermissionAllowed>());
  });
}

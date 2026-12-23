import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/permission_bloc.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';
import 'package:spectra/features/device/domain/usecases/open_permission_settings.dart';

const _denied = PermissionStatus(state: PermissionState.denied);
const _declined = PermissionStatus(
  state: PermissionState.denied,
  declined: true,
);
const _granted = PermissionStatus(state: PermissionState.granted);
const _forever = PermissionStatus(state: PermissionState.permanentlyDenied);
const _foreverDeclined = PermissionStatus(
  state: PermissionState.permanentlyDenied,
  declined: true,
);
const _serviceOff = PermissionStatus(
  state: PermissionState.granted,
  serviceOn: false,
);

class _Check implements UseCase<PermissionStatus, AppPermission> {
  _Check(this.statuses);

  final Map<AppPermission, Result<PermissionStatus>> statuses;

  @override
  Future<Result<PermissionStatus>> call(AppPermission params) async =>
      statuses[params]!;
}

class _Spy implements UseCase<PermissionStatus, AppPermission> {
  _Spy(this.inner, this.reads);

  final _Check inner;
  final List<AppPermission> reads;

  @override
  Future<Result<PermissionStatus>> call(AppPermission params) {
    reads.add(params);
    return inner(params);
  }
}

class _Request implements UseCase<PermissionStatus, AppPermission> {
  _Request(this.result);

  final PermissionStatus result;
  final calls = <AppPermission>[];

  @override
  Future<Result<PermissionStatus>> call(AppPermission params) async {
    calls.add(params);
    return Success(result);
  }
}

class _Decline implements UseCase<void, AppPermission> {
  final calls = <AppPermission>[];

  @override
  Future<Result<void>> call(AppPermission params) async {
    calls.add(params);
    return const Success<void>(null);
  }
}

class _Open implements UseCase<void, PermissionSettings> {
  final calls = <PermissionSettings>[];

  @override
  Future<Result<void>> call(PermissionSettings params) async {
    calls.add(params);
    return const Success<void>(null);
  }
}

void main() {
  late Map<AppPermission, Result<PermissionStatus>> statuses;
  late _Check check;
  late _Request request;
  late _Decline decline;
  late _Open open;

  setUp(() {
    statuses = {
      AppPermission.location: const Success(_denied),
      AppPermission.phone: const Success(_denied),
    };
    check = _Check(statuses);
    request = _Request(_granted);
    decline = _Decline();
    open = _Open();
  });

  PermissionBloc build() => PermissionBloc(check, request, decline, open);

  PermissionsState at({
    required Map<AppPermission, PermissionStatus> map,
    AppPermission? notice,
    int id = 0,
    bool justGranted = false,
  }) => PermissionsState(
    statuses: map,
    notice: notice,
    noticeId: id,
    justGranted: justGranted,
  );

  blocTest<PermissionBloc, PermissionsState>(
    'both denied: notice location, then phone, then none',
    build: build,
    act: (b) async {
      b.add(const PermissionsTabShown());
      b.add(const PermissionNotNow(AppPermission.location));
      b.add(const PermissionNotNow(AppPermission.phone));
    },
    expect: () => [
      at(
        map: {AppPermission.location: _denied, AppPermission.phone: _denied},
        notice: AppPermission.location,
        id: 1,
      ),
      at(
        map: {AppPermission.location: _declined, AppPermission.phone: _denied},
        notice: AppPermission.phone,
        id: 2,
      ),
      at(
        map: {
          AppPermission.location: _declined,
          AppPermission.phone: _declined,
        },
        id: 2,
      ),
    ],
    verify: (_) =>
        expect(decline.calls, [AppPermission.location, AppPermission.phone]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'declined location on start: notice phone only',
    build: () {
      statuses[AppPermission.location] = const Success(_declined);
      return build();
    },
    act: (b) => b.add(const PermissionsTabShown()),
    expect: () => [
      at(
        map: {AppPermission.location: _declined, AppPermission.phone: _denied},
        notice: AppPermission.phone,
        id: 1,
      ),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'both granted: no notice',
    build: () {
      statuses[AppPermission.location] = const Success(_granted);
      statuses[AppPermission.phone] = const Success(_granted);
      return build();
    },
    act: (b) => b.add(const PermissionsTabShown()),
    expect: () => [
      at(
        map: {AppPermission.location: _granted, AppPermission.phone: _granted},
      ),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'the tab shown twice starts the flow once',
    build: build,
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionsTabShown());
    },
    expect: () => [isA<PermissionsState>()],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'allowing asks the system, marks it granted and moves to the next notice',
    build: build,
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.location));
    },
    skip: 1,
    expect: () => [
      at(
        map: {AppPermission.location: _granted, AppPermission.phone: _denied},
        notice: AppPermission.phone,
        id: 2,
        justGranted: true,
      ),
    ],
    verify: (_) => expect(request.calls, [AppPermission.location]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'permanently denied: notice stays, settings open the app page, '
    'recheck granted sets justGranted',
    build: () {
      statuses[AppPermission.location] = const Success(_forever);
      statuses[AppPermission.phone] = const Success(_granted);
      return build();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      b.add(const PermissionSettingsOpened(AppPermission.location));
      await Future<void>.delayed(Duration.zero);
      statuses[AppPermission.location] = const Success(_granted);
      b.add(const PermissionsRechecked());
    },
    expect: () => [
      at(
        map: {AppPermission.location: _forever, AppPermission.phone: _granted},
        notice: AppPermission.location,
        id: 1,
      ),
      at(
        map: {AppPermission.location: _granted, AppPermission.phone: _granted},
        id: 1,
        justGranted: true,
      ),
    ],
    verify: (_) => expect(open.calls, [PermissionSettings.app]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'granted with location services off: no notice, settings open location',
    build: () {
      statuses[AppPermission.location] = const Success(_serviceOff);
      statuses[AppPermission.phone] = const Success(_granted);
      return build();
    },
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionSettingsOpened(AppPermission.location));
    },
    expect: () => [
      at(
        map: {
          AppPermission.location: _serviceOff,
          AppPermission.phone: _granted,
        },
      ),
    ],
    verify: (_) => expect(open.calls, [PermissionSettings.location]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'a failed recheck keeps the previous status',
    build: build,
    act: (b) async {
      b.add(const PermissionsTabShown());
      await Future<void>.delayed(Duration.zero);
      statuses[AppPermission.location] = const ResultFailure(
        UnexpectedFailure(),
      );
      b.add(const PermissionsRechecked());
    },
    skip: 1,
    expect: () => [
      at(
        map: {AppPermission.location: _denied, AppPermission.phone: _denied},
        id: 1,
      ),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'a permission refused by the system is not offered again',
    build: () {
      request = _Request(_forever);
      return build();
    },
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.location));
      b.add(const PermissionAllowed(AppPermission.phone));
    },
    skip: 2,
    expect: () => [
      at(
        map: {
          AppPermission.location: _foreverDeclined,
          AppPermission.phone: _foreverDeclined,
        },
        id: 2,
      ),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'a system refusal is remembered; a grant is not declined',
    build: () {
      request = _Request(_forever);
      return build();
    },
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.location));
    },
    verify: (_) => expect(decline.calls, [AppPermission.location]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'a granted request does not decline',
    build: build,
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.location));
    },
    verify: (_) => expect(decline.calls, isEmpty),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'not now on phone after location was refused leaves no notice',
    build: () {
      request = _Request(_forever);
      return build();
    },
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.location));
      b.add(const PermissionNotNow(AppPermission.phone));
    },
    skip: 2,
    expect: () => [
      at(
        map: {
          AppPermission.location: _foreverDeclined,
          AppPermission.phone: _declined,
        },
        id: 2,
      ),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'a recheck after a start where every read failed issues the first notice',
    build: () {
      statuses[AppPermission.location] = const ResultFailure(
        UnexpectedFailure(),
      );
      statuses[AppPermission.phone] = const ResultFailure(UnexpectedFailure());
      return build();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      await Future<void>.delayed(Duration.zero);
      statuses[AppPermission.location] = const Success(_denied);
      statuses[AppPermission.phone] = const Success(_denied);
      b.add(const PermissionsRechecked());
    },
    skip: 1,
    expect: () => [
      at(
        map: {AppPermission.location: _denied, AppPermission.phone: _denied},
        notice: AppPermission.location,
        id: 1,
      ),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'dashboard bloc: only notification is read and offered',
    build: () {
      statuses[AppPermission.notification] = const Success(_denied);
      return PermissionBloc(
        check,
        request,
        decline,
        open,
        permissions: const [AppPermission.notification],
      );
    },
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionNotNow(AppPermission.notification));
    },
    expect: () => [
      at(
        map: {AppPermission.notification: _denied},
        notice: AppPermission.notification,
        id: 1,
      ),
      at(map: {AppPermission.notification: _declined}, id: 1),
    ],
    verify: (_) => expect(decline.calls, [AppPermission.notification]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'dashboard bloc: notification already granted shows no notice',
    build: () {
      statuses[AppPermission.notification] = const Success(_granted);
      return PermissionBloc(
        check,
        request,
        decline,
        open,
        permissions: const [AppPermission.notification],
      );
    },
    act: (b) => b.add(const PermissionsTabShown()),
    expect: () => [
      at(map: {AppPermission.notification: _granted}),
    ],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'microphone bloc: only the microphone is read and offered',
    build: () {
      statuses[AppPermission.microphone] = const Success(_denied);
      return PermissionBloc(
        check,
        request,
        decline,
        open,
        permissions: const [AppPermission.microphone],
      );
    },
    act: (b) {
      b.add(const PermissionsTabShown());
      b.add(const PermissionNotNow(AppPermission.microphone));
    },
    expect: () => [
      at(
        map: {AppPermission.microphone: _denied},
        notice: AppPermission.microphone,
        id: 1,
      ),
      at(map: {AppPermission.microphone: _declined}, id: 1),
    ],
    verify: (_) => expect(decline.calls, [AppPermission.microphone]),
  );

  PermissionBloc micBloc() => PermissionBloc(
    check,
    request,
    decline,
    open,
    permissions: const [AppPermission.microphone],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'microphone: a system refusal is declined and not offered again',
    build: () {
      statuses[AppPermission.microphone] = const Success(_denied);
      request = _Request(_denied);
      return micBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.microphone));
      await Future<void>.delayed(Duration.zero);
      b.add(const PermissionsRechecked());
    },
    skip: 1,
    expect: () => [
      at(map: {AppPermission.microphone: _declined}, id: 1),
      at(map: {AppPermission.microphone: _denied}, id: 1),
    ],
    verify: (b) => expect(b.state.notice, isNull),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'microphone: an explicit allow after a decline requests it again',
    build: () {
      statuses[AppPermission.microphone] = const Success(_declined);
      return micBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      await Future<void>.delayed(Duration.zero);
      b.add(const PermissionAllowed(AppPermission.microphone));
    },
    skip: 1,
    expect: () => [
      at(map: {AppPermission.microphone: _granted}, justGranted: true),
    ],
    verify: (_) => expect(request.calls, [AppPermission.microphone]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'microphone: allow on a permanently denied one opens the settings',
    build: () {
      statuses[AppPermission.microphone] = const Success(_forever);
      return micBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      await Future<void>.delayed(Duration.zero);
      b.add(const PermissionAllowed(AppPermission.microphone));
    },
    verify: (_) {
      expect(open.calls, [PermissionSettings.app]);
      expect(request.calls, isEmpty);
    },
  );

  blocTest<PermissionBloc, PermissionsState>(
    'microphone: granted in the settings, then rechecked, is just granted',
    build: () {
      statuses[AppPermission.microphone] = const Success(_foreverDeclined);
      return micBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      await Future<void>.delayed(Duration.zero);
      statuses[AppPermission.microphone] = const Success(_granted);
      b.add(const PermissionsRechecked());
    },
    skip: 1,
    expect: () => [
      at(map: {AppPermission.microphone: _granted}, justGranted: true),
    ],
  );

  test('the network-tab bloc never reads or offers the microphone', () async {
    final reads = <AppPermission>[];
    statuses[AppPermission.microphone] = const Success(_denied);
    final b = PermissionBloc(_Spy(check, reads), request, decline, open);
    b.add(const PermissionsTabShown());
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(reads, isNot(contains(AppPermission.microphone)));
    expect(b.state.statuses.keys, isNot(contains(AppPermission.microphone)));
    expect(b.state.notice, isNot(AppPermission.microphone));
    await b.close();
  });

  test('the network-tab bloc still reads location and phone only', () async {
    statuses[AppPermission.notification] = const Success(_denied);
    final b = build();
    expect(b.permissions, [AppPermission.location, AppPermission.phone]);
    await b.close();
  });

  PermissionBloc activityBloc() => PermissionBloc(
    check,
    request,
    decline,
    open,
    permissions: const [AppPermission.activity],
  );

  blocTest<PermissionBloc, PermissionsState>(
    'activity: denied is offered once, then a grant is just granted',
    build: () {
      statuses[AppPermission.activity] = const Success(_denied);
      return activityBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      b.add(const PermissionAllowed(AppPermission.activity));
    },
    expect: () => [
      at(
        map: {AppPermission.activity: _denied},
        notice: AppPermission.activity,
        id: 1,
      ),
      at(map: {AppPermission.activity: _granted}, id: 1, justGranted: true),
    ],
    verify: (_) => expect(request.calls, [AppPermission.activity]),
  );

  blocTest<PermissionBloc, PermissionsState>(
    'activity: not now is remembered and not offered again',
    build: () {
      statuses[AppPermission.activity] = const Success(_denied);
      return activityBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      b.add(const PermissionNotNow(AppPermission.activity));
      b.add(const PermissionsRechecked());
    },
    skip: 1,
    expect: () => [
      at(map: {AppPermission.activity: _declined}, id: 1),
      at(map: {AppPermission.activity: _denied}, id: 1),
    ],
    verify: (b) {
      expect(decline.calls, [AppPermission.activity]);
      expect(b.state.notice, isNull);
    },
  );

  blocTest<PermissionBloc, PermissionsState>(
    'activity: returning from the settings with it granted refreshes',
    build: () {
      statuses[AppPermission.activity] = const Success(_forever);
      return activityBloc();
    },
    act: (b) async {
      b.add(const PermissionsTabShown());
      await Future<void>.delayed(Duration.zero);
      statuses[AppPermission.activity] = const Success(_granted);
      b.add(const PermissionsRechecked());
    },
    skip: 1,
    expect: () => [
      at(map: {AppPermission.activity: _granted}, id: 1, justGranted: true),
    ],
  );
}

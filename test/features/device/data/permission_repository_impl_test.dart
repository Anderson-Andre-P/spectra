import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/features/device/data/permission_gateway.dart';
import 'package:spectra/features/device/data/permission_repository_impl.dart';
import 'package:spectra/features/device/domain/entities/app_permission.dart';

class _Gateway extends PermissionGateway {
  _Gateway(this.current, {this.serviceOn = true});

  ph.PermissionStatus current;
  bool serviceOn;
  ph.PermissionStatus? afterRequest;
  var appSettingsOpened = false;

  @override
  Future<ph.PermissionStatus> status(AppPermission p) async => current;

  @override
  Future<ph.PermissionStatus> request(AppPermission p) async =>
      current = afterRequest ?? current;

  @override
  Future<bool> locationServiceOn() async => serviceOn;

  @override
  Future<void> openAppSettings() async => appSettingsOpened = true;
}

class _Channel implements DeviceChannel {
  var locationOpened = false;

  @override
  Future<Map<String, Object?>> read(String section) async => const {};

  @override
  Stream<Map<String, Object?>> sensors() => const Stream.empty();

  @override
  Future<void> openLocationSettings() async => locationOpened = true;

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

Future<(PermissionRepositoryImpl, _Gateway, _Channel)> _make(
  ph.PermissionStatus s, {
  bool serviceOn = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final gateway = _Gateway(s, serviceOn: serviceOn);
  final channel = _Channel();
  final repo = PermissionRepositoryImpl(
    gateway,
    await SharedPreferences.getInstance(),
    channel,
  );
  return (repo, gateway, channel);
}

void main() {
  const mapping = {
    ph.PermissionStatus.granted: PermissionState.granted,
    ph.PermissionStatus.limited: PermissionState.granted,
    ph.PermissionStatus.permanentlyDenied: PermissionState.permanentlyDenied,
    ph.PermissionStatus.restricted: PermissionState.permanentlyDenied,
    ph.PermissionStatus.denied: PermissionState.denied,
    ph.PermissionStatus.provisional: PermissionState.denied,
  };

  for (final MapEntry(key: raw, value: expected) in mapping.entries) {
    test('maps $raw to $expected', () async {
      final (repo, _, _) = await _make(raw);
      expect((await repo.status(AppPermission.phone)).state, expected);
    });
  }

  test('decline is remembered by status, per permission', () async {
    final (repo, _, _) = await _make(ph.PermissionStatus.denied);
    expect((await repo.status(AppPermission.phone)).declined, isFalse);
    await repo.decline(AppPermission.phone);
    expect((await repo.status(AppPermission.phone)).declined, isTrue);
    expect((await repo.status(AppPermission.location)).declined, isFalse);
  });

  test('request clears the declined mark and returns the new state', () async {
    final (repo, gateway, _) = await _make(ph.PermissionStatus.denied);
    await repo.decline(AppPermission.phone);
    gateway.afterRequest = ph.PermissionStatus.granted;
    final status = await repo.request(AppPermission.phone);
    expect(status.state, PermissionState.granted);
    expect(status.declined, isFalse);
  });

  test('location reports whether the service is on', () async {
    final (repo, _, _) = await _make(
      ph.PermissionStatus.granted,
      serviceOn: false,
    );
    expect((await repo.status(AppPermission.location)).serviceOn, isFalse);
    expect((await repo.status(AppPermission.phone)).serviceOn, isTrue);
  });

  test('notification keeps its own declined mark and has no service', () async {
    final (repo, _, _) = await _make(ph.PermissionStatus.denied);
    await repo.decline(AppPermission.notification);
    final status = await repo.status(AppPermission.notification);
    expect(status.declined, isTrue);
    expect(status.serviceOn, isTrue);
    expect((await repo.status(AppPermission.phone)).declined, isFalse);
  });

  test(
    'microphone keeps perm.declined.microphone and has no service',
    () async {
      final (repo, _, _) = await _make(ph.PermissionStatus.denied);
      await repo.decline(AppPermission.microphone);
      final status = await repo.status(AppPermission.microphone);
      expect(status.declined, isTrue);
      expect(status.serviceOn, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('perm.declined.microphone'), isTrue);
      expect((await repo.status(AppPermission.notification)).declined, isFalse);
    },
  );

  test('opens the app settings through the gateway', () async {
    final (repo, gateway, _) = await _make(ph.PermissionStatus.denied);
    await repo.openAppSettings();
    expect(gateway.appSettingsOpened, isTrue);
  });

  test('opens the location settings through the device channel', () async {
    final (repo, _, channel) = await _make(ph.PermissionStatus.denied);
    await repo.openLocationSettings();
    expect(channel.locationOpened, isTrue);
  });
}

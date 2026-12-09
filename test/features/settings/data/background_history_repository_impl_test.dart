import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/features/settings/data/background_history_repository_impl.dart';

class _Channel implements DeviceChannel {
  bool enabled = false;
  Object? error;
  final calls = <String>[];

  @override
  Future<bool> historyEnabled() async {
    calls.add('historyEnabled');
    final e = error;
    if (e != null) throw e;
    return enabled;
  }

  @override
  Future<void> setHistoryEnabled(bool on) async => calls.add('set($on)');

  @override
  Future<void> startHistory() async => calls.add('start');

  @override
  Future<void> stopHistory() async => calls.add('stop');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Channel channel;
  late BackgroundHistoryRepositoryImpl repo;

  setUp(() {
    channel = _Channel();
    repo = BackgroundHistoryRepositoryImpl(channel);
  });

  test('isEnabled reads the channel each time', () async {
    expect(await repo.isEnabled(), isFalse);
    channel.enabled = true;
    expect(await repo.isEnabled(), isTrue);
    expect(channel.calls, ['historyEnabled', 'historyEnabled']);
  });

  test('turning on saves the flag then starts the service', () async {
    await repo.setEnabled(true);
    expect(channel.calls, ['set(true)', 'start']);
  });

  test('turning off saves the flag then stops the service', () async {
    await repo.setEnabled(false);
    expect(channel.calls, ['set(false)', 'stop']);
  });

  test('a channel failure propagates', () {
    channel.error = const UnavailableException('boom');
    expect(repo.isEnabled(), throwsA(isA<UnavailableException>()));
  });
}

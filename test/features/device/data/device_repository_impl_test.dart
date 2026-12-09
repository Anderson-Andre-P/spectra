import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/features/device/data/device_repository_impl.dart';

class _FakeChannel implements DeviceChannel {
  _FakeChannel(this.sections, {this.events = const []});

  final Map<String, Map<String, Object?>> sections;
  final List<Map<String, Object?>> events;
  final asked = <String>[];

  @override
  Future<Map<String, Object?>> read(String section) async {
    asked.add(section);
    final data = sections[section];
    if (data == null) throw UnavailableException('no $section');
    return data;
  }

  @override
  Stream<Map<String, Object?>> sensors() => Stream.fromIterable(events);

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

void main() {
  test('asks the channel for the right section and parses it', () async {
    final channel = _FakeChannel({
      'cpu': {'chipset': 'Tensor G3'},
      'battery': {'levelPercent': 82},
      'apps': {
        'apps': [
          {'name': 'Chrome', 'packageName': 'com.android.chrome'},
        ],
      },
    });
    final repo = DeviceRepositoryImpl(channel);

    expect((await repo.cpu()).chipset, 'Tensor G3');
    expect((await repo.battery()).levelPercent, 82);
    expect((await repo.apps()).single.name, 'Chrome');
    expect(channel.asked, ['cpu', 'battery', 'apps']);
  });

  test('lets an unavailable section propagate', () {
    final repo = DeviceRepositoryImpl(_FakeChannel({}));
    expect(repo.gpu(), throwsA(isA<UnavailableException>()));
  });

  test('maps the sensor stream to readings', () async {
    final repo = DeviceRepositoryImpl(
      _FakeChannel(
        {},
        events: [
          {
            'light': [320],
          },
        ],
      ),
    );
    final first = await repo.watchSensors().first;
    expect(first['light'], [320.0]);
  });
}

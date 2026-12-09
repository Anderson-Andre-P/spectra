import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/data/history_repository_impl.dart';
import 'package:spectra/features/device/domain/entities/reading_sample.dart';
import 'package:spectra/features/device/domain/usecases/read_history.dart';
import 'package:spectra/features/device/domain/usecases/start_history.dart';

class _Channel implements DeviceChannel {
  _Channel({this.points = const [], this.enabled = true, this.fails = false});

  final List<Map<String, Object?>> points;
  final bool enabled;
  final bool fails;
  DateTime? askedSince;
  var started = 0;

  @override
  Future<List<Map<String, Object?>>> history(DateTime since) async {
    askedSince = since;
    if (fails) throw const UnavailableException('no history');
    return points;
  }

  @override
  Future<void> startHistory() async {
    if (fails) throw const UnavailableException('no history');
    started++;
  }

  @override
  Future<bool> historyEnabled() async => enabled;

  @override
  Future<void> stopHistory() async {}

  @override
  Future<void> setHistoryEnabled(bool on) async {}

  @override
  Future<Map<String, Object?>> read(String section) async => const {};

  @override
  Stream<Map<String, Object?>> sensors() => const Stream.empty();

  @override
  Future<void> openLocationSettings() async {}
}

void main() {
  final since = DateTime.fromMillisecondsSinceEpoch(1000);

  test('parses a point and passes the time to the channel', () async {
    final channel = _Channel(
      points: [
        {
          'at': 2000,
          'cpu': 12,
          'gpu': null,
          'ram': 55.5,
          'battery': 80.0,
          'cpuTemp': 41.2,
          'batteryTemp': 30.0,
        },
      ],
    );
    final samples = await HistoryRepositoryImpl(channel).since(since);
    expect(channel.askedSince, since);
    expect(samples, [
      ReadingSample(
        at: DateTime.fromMillisecondsSinceEpoch(2000),
        values: const {
          Reading.cpu: 12.0,
          Reading.gpu: null,
          Reading.ram: 55.5,
          Reading.battery: 80.0,
          Reading.cpuTemp: 41.2,
          Reading.batteryTemp: 30.0,
        },
      ),
    ]);
  });

  test(
    'a wrong type is a null value and a missing at skips the point',
    () async {
      final channel = _Channel(
        points: [
          {'at': 2000, 'cpu': 'high', 'ram': 10},
          {'cpu': 50},
          {'at': 'now', 'cpu': 50},
          {'at': 9000000000000000, 'cpu': 50},
        ],
      );
      final samples = await HistoryRepositoryImpl(channel).since(since);
      expect(samples, hasLength(1));
      expect(samples.single.values[Reading.cpu], isNull);
      expect(samples.single.values[Reading.ram], 10.0);
      expect(samples.single.values[Reading.battery], isNull);
    },
  );

  test('start does nothing when the history is off', () async {
    final channel = _Channel(enabled: false);
    await HistoryRepositoryImpl(channel).start();
    expect(channel.started, 0);
  });

  test('start starts the service when the history is on', () async {
    final channel = _Channel();
    await HistoryRepositoryImpl(channel).start();
    expect(channel.started, 1);
  });

  test('ReadHistory returns the samples', () async {
    final channel = _Channel(
      points: [
        {'at': 2000, 'cpu': 1},
      ],
    );
    final result = await ReadHistory(HistoryRepositoryImpl(channel))(since);
    expect(result, isA<Success<List<ReadingSample>>>());
  });

  test('a channel failure is a failure result, never a throw', () async {
    final repo = HistoryRepositoryImpl(_Channel(fails: true));
    expect(
      await ReadHistory(repo)(since),
      isA<ResultFailure<List<ReadingSample>>>(),
    );
    final started = await StartHistory(repo)(const NoParams());
    expect(started, isA<ResultFailure<void>>());
    expect((started as ResultFailure<void>).failure, isA<Failure>());
  });
}

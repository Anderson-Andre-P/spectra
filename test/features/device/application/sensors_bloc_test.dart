import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/section_state.dart';
import 'package:spectra/features/device/application/sensors_bloc.dart';
import 'package:spectra/features/device/domain/entities/sensors_info.dart';
import 'package:spectra/features/device/domain/repositories/device_repository.dart';
import 'package:spectra/features/device/domain/usecases/watch_sensors.dart';

class _Info implements UseCase<SensorsInfo, NoParams> {
  _Info(this.result);

  final Result<SensorsInfo> result;

  @override
  Future<Result<SensorsInfo>> call(NoParams params) async => result;
}

class _Repo implements DeviceRepository {
  final controller = StreamController<SensorReadings>.broadcast();

  @override
  Stream<SensorReadings> watchSensors() => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  const info = SensorsInfo(total: 2, available: ['light']);
  late _Repo repo;

  setUp(() => repo = _Repo());
  tearDown(() => repo.controller.close());

  SensorsBloc build(Result<SensorsInfo> r) =>
      SensorsBloc(_Info(r), WatchSensors(repo));

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('loads the sensors, then follows the live values', () async {
    final bloc = build(const Success(info))..add(const SensorsStarted());
    await settle();
    expect(bloc.state.info, info);

    repo.controller.add(
      const SensorReadings({
        'light': [320],
      }),
    );
    await settle();
    expect(bloc.state.readings['light'], [320.0]);
    expect(bloc.state.status, SectionStatus.ready);
    await bloc.close();
  });

  test('keeps the recent readings of each sensor for a sparkline', () async {
    final bloc = build(const Success(info))..add(const SensorsStarted());
    await settle();
    for (var i = 0; i < SensorsBloc.historyLimit + 3; i++) {
      repo.controller.add(
        SensorReadings({
          'light': [i.toDouble()],
          'gyroscope': [3, 4, 0],
        }),
      );
      await settle();
    }
    final light = bloc.state.history['light']!;
    expect(light, hasLength(SensorsBloc.historyLimit));
    expect(light.first, 3);
    expect(light.last, SensorsBloc.historyLimit + 2);
    // An axis sensor is plotted by the length of its vector.
    expect(bloc.state.history['gyroscope']!.first, 5);
    await bloc.close();
  });

  test('a reading is one number: the value or the length of the vector', () {
    const readings = SensorReadings({
      'light': [320],
      'gravity': [0, 3, 4],
      'empty': [],
    });
    expect(readings.magnitude('light'), 320);
    expect(readings.magnitude('gravity'), 5);
    expect(readings.magnitude('empty'), isNull);
    expect(readings.magnitude('missing'), isNull);
  });

  test('stops following while paused and follows again on resume', () async {
    final bloc = build(const Success(info))..add(const SensorsStarted());
    await settle();
    bloc.add(const SensorsPaused());
    await settle();
    expect(repo.controller.hasListener, isFalse);

    bloc.add(const SensorsResumed());
    await settle();
    expect(repo.controller.hasListener, isTrue);
    await bloc.close();
    expect(repo.controller.hasListener, isFalse);
  });

  test('a failure to list the sensors is shown', () async {
    final bloc = build(const ResultFailure(UnavailableFailure()))
      ..add(const SensorsStarted());
    await settle();
    expect(bloc.state.status, SectionStatus.failure);
    expect(bloc.state.failure, const UnavailableFailure());
    expect(repo.controller.hasListener, isFalse);
    await bloc.close();
  });
}

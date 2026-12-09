import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device/application/dashboard_bloc.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/domain/entities/reading_sample.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/domain/repositories/dashboard_prefs_repository.dart';
import 'package:spectra/features/device/domain/repositories/history_repository.dart';
import 'package:spectra/features/device/domain/usecases/read_dashboard_period.dart';
import 'package:spectra/features/device/domain/usecases/read_history.dart';
import 'package:spectra/features/device/domain/usecases/save_dashboard_period.dart';
import 'package:spectra/features/device/domain/usecases/start_history.dart';

class _History implements HistoryRepository {
  _History({this.fail = false});

  final bool fail;
  Completer<void>? gate;
  final List<ReadingSample> stored = [];
  final List<DateTime> asked = [];
  var started = 0;

  @override
  Future<List<ReadingSample>> since(DateTime t) async {
    asked.add(t);
    await gate?.future;
    if (fail) throw const AppException('store unreadable');
    return [
      for (final s in stored)
        if (!s.at.isBefore(t)) s,
    ];
  }

  @override
  Future<void> start() async {
    started++;
    if (fail) throw const AppException('service refused');
  }
}

class _Prefs implements DashboardPrefsRepository {
  _Prefs(this.period);

  DashboardPeriod period;
  var failRead = false;

  @override
  DashboardPeriod readPeriod() {
    if (failRead) throw const AppException('prefs unreadable');
    return period;
  }

  @override
  Future<void> savePeriod(DashboardPeriod p) async => period = p;
}

ReadingSample _cpu(DateTime at, double v) =>
    ReadingSample(at: at, values: {Reading.cpu: v});

DeviceOverview _cpuOverview(double v) =>
    DeviceOverview(cpu: CpuInfo(usagePercent: v));

void main() {
  final t0 = DateTime(2026, 12, 9, 10);
  late DateTime clock;
  late _History history;
  late _Prefs prefs;

  DashboardBloc build() => DashboardBloc(
    readPeriod: ReadDashboardPeriod(prefs),
    savePeriod: SaveDashboardPeriod(prefs),
    startHistory: StartHistory(history),
    readHistory: ReadHistory(history),
    now: () => clock,
  );

  setUp(() {
    clock = t0;
    history = _History();
    prefs = _Prefs(DashboardPeriod.fiveMinutes);
  });

  test('starts on five minutes with no series', () {
    final bloc = build();
    addTearDown(bloc.close);

    expect(bloc.state, const DashboardState());
    expect(bloc.state.period, DashboardPeriod.fiveMinutes);
    expect(bloc.state.series, isEmpty);
  });

  blocTest<DashboardBloc, DashboardState>(
    'start loads the stored samples and emits every series for the saved '
    'period',
    setUp: () {
      prefs.period = DashboardPeriod.oneMinute;
      history.stored.addAll([
        _cpu(t0.subtract(const Duration(minutes: 80)), 99),
        _cpu(t0.subtract(const Duration(seconds: 10)), 10),
        _cpu(t0.subtract(const Duration(seconds: 4)), 20),
      ]);
    },
    build: build,
    act: (b) => b.add(const DashboardStarted()),
    verify: (b) {
      expect(history.started, 1);
      expect(history.asked, [t0.subtract(const Duration(minutes: 70))]);
      expect(b.state.period, DashboardPeriod.oneMinute);
      expect(b.state.series.keys.toSet(), Reading.values.toSet());
      final cpu = b.state.series[Reading.cpu]!;
      expect(cpu.points, hasLength(30)); // 1 min of 2 s slots
      expect(cpu.current, 20);
      expect(cpu.min, 10);
      expect(cpu.max, 20);
    },
  );

  test('resuming after 10 minutes fills the gap from storage, with no '
      'duplicate or out-of-order points', () async {
    final bloc = build()..add(const DashboardStarted());
    addTearDown(bloc.close);
    await pumpEventQueue();

    // Live readings before leaving, valued apart from the stored ones (100 +
    // seconds since t0) so a duplicate would show in an average.
    for (var s = 0; s <= 4; s += 2) {
      clock = t0.add(Duration(seconds: s));
      bloc.add(DashboardReadingAdded(_cpuOverview(100 + s.toDouble())));
      await pumpEventQueue();
    }
    final lastLive = clock;

    // The service kept recording while away (value = seconds since t0),
    // overlapping the last live one 300 ms later.
    for (var s = 0; s <= 600; s += 2) {
      final at = t0.add(Duration(seconds: s, milliseconds: 300));
      history.stored.add(_cpu(at, s.toDouble()));
    }
    clock = t0.add(const Duration(minutes: 10, seconds: 1));
    history.asked.clear();

    bloc.add(const DashboardResumed());
    await pumpEventQueue();

    expect(history.asked, [lastLive]);
    final cpu = bloc.state.series[Reading.cpu]!;
    expect(cpu.points, hasLength(150)); // 5 min of 2 s slots
    expect(cpu.points.every((p) => p != null), isTrue);
    final values = cpu.points.whereType<double>().toList();
    for (var i = 1; i < values.length; i++) {
      expect(values[i], greaterThan(values[i - 1]), reason: 'slot $i');
    }
    expect(cpu.current, 600);

    // The 15 s bucket at t0 holds live 100 and 102, the stored 4 that
    // replaced the live 104 (merged, not doubled), then stored 6 to 14.
    bloc.add(const DashboardPeriodChanged(DashboardPeriod.thirtyMinutes));
    await pumpEventQueue();
    final buckets = bloc.state.series[Reading.cpu]!.points;
    final atT0 = buckets.length - 1 - 601 ~/ 15;
    expect(buckets[atT0 - 1], isNull);
    expect(
      buckets[atT0],
      closeTo((100 + 102 + 4 + 6 + 8 + 10 + 12 + 14) / 8, 1e-9),
    );
    expect(
      buckets[atT0 + 1],
      closeTo((16 + 18 + 20 + 22 + 24 + 26 + 28) / 7, 1e-9),
    );

    // Live readings keep coming after the merged ones.
    clock = clock.add(const Duration(seconds: 2));
    bloc.add(DashboardReadingAdded(_cpuOverview(602)));
    await pumpEventQueue();
    expect(bloc.state.series[Reading.cpu]!.current, 602);
  });

  test('a period chosen while the dashboard loads is kept', () async {
    prefs.period = DashboardPeriod.oneMinute;
    final bloc = build();
    addTearDown(bloc.close);

    bloc
      ..add(const DashboardStarted())
      ..add(const DashboardPeriodChanged(DashboardPeriod.oneHour));
    await pumpEventQueue();

    expect(bloc.state.period, DashboardPeriod.oneHour);
    expect(bloc.state.series[Reading.cpu]!.points, hasLength(120));
    expect(prefs.period, DashboardPeriod.oneHour);
  });

  test(
    'the saved period is shown while the history is still loading',
    () async {
      prefs.period = DashboardPeriod.oneMinute;
      history.gate = Completer<void>();
      final bloc = build();
      addTearDown(bloc.close);
      final periods = <DashboardPeriod>[];
      final sub = bloc.stream.listen((s) => periods.add(s.period));
      addTearDown(sub.cancel);

      bloc.add(const DashboardStarted());
      await pumpEventQueue();
      bloc.add(DashboardReadingAdded(_cpuOverview(5)));
      await pumpEventQueue();
      history.gate!.complete();
      await pumpEventQueue();

      expect(periods, isNotEmpty);
      expect(periods, everyElement(DashboardPeriod.oneMinute));
    },
  );

  test('resuming with an empty history reads the last 70 minutes', () async {
    final bloc = build();
    addTearDown(bloc.close);

    bloc.add(const DashboardResumed());
    await pumpEventQueue();

    expect(history.asked, [t0.subtract(const Duration(minutes: 70))]);
  });

  blocTest<DashboardBloc, DashboardState>(
    'changing the period saves it and re-emits the series for it',
    build: build,
    act: (b) async {
      b.add(DashboardReadingAdded(_cpuOverview(40)));
      await pumpEventQueue();
      b.add(const DashboardPeriodChanged(DashboardPeriod.oneHour));
    },
    verify: (b) {
      expect(prefs.period, DashboardPeriod.oneHour);
      expect(b.state.period, DashboardPeriod.oneHour);
      final cpu = b.state.series[Reading.cpu]!;
      expect(cpu.points, hasLength(120)); // 1 h of 30 s buckets
      expect(cpu.current, 40);
    },
  );

  blocTest<DashboardBloc, DashboardState>(
    'a reading the phone does not give stays a gap, never a zero',
    build: build,
    act: (b) async {
      for (var s = 0; s < 3; s++) {
        clock = t0.add(Duration(seconds: s * 2));
        b.add(DashboardReadingAdded(_cpuOverview(30)));
        await pumpEventQueue();
      }
    },
    verify: (b) {
      expect(b.state.series.keys.toSet(), Reading.values.toSet());
      for (final r in Reading.values.where((r) => r != Reading.cpu)) {
        final series = b.state.series[r]!;
        expect(series.points.every((p) => p == null), isTrue, reason: '$r');
        expect(series.current, isNull, reason: '$r');
        expect(series.collecting, isTrue, reason: '$r');
      }
      expect(b.state.series[Reading.cpu]!.collecting, isFalse);
    },
  );

  test('keeps the last cpu source across a read that names none', () async {
    final bloc = build();
    addTearDown(bloc.close);
    bloc.add(
      const DashboardReadingAdded(
        DeviceOverview(
          cpu: CpuInfo(usagePercent: 30, usageSource: CpuUsageSource.frequency),
        ),
      ),
    );
    await pumpEventQueue();
    expect(bloc.state.cpuUsageSource, CpuUsageSource.frequency);
    bloc.add(const DashboardReadingAdded(DeviceOverview(cpu: CpuInfo())));
    await pumpEventQueue();
    expect(bloc.state.cpuUsageSource, CpuUsageSource.frequency);
  });

  group('unavailable readings', () {
    Future<DashboardBloc> readTwice(
      DeviceOverview first, [
      DeviceOverview? second,
    ]) async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(DashboardReadingAdded(first));
      await pumpEventQueue();
      expect(bloc.state.unavailable, isEmpty, reason: 'one read never decides');
      clock = clock.add(const Duration(seconds: 2));
      bloc.add(DashboardReadingAdded(second ?? first));
      await pumpEventQueue();
      return bloc;
    }

    test('a cpu and gpu absent from two reads are unavailable', () async {
      final bloc = await readTwice(const DeviceOverview(cpu: CpuInfo()));
      expect(bloc.state.unavailable, {Reading.cpu, Reading.gpu});
    });

    test('a source without a value counts as given', () async {
      final bloc = await readTwice(
        const DeviceOverview(cpu: CpuInfo(usageSource: CpuUsageSource.stat)),
      );
      expect(bloc.state.unavailable, {Reading.gpu});
    });

    test('the empty priming read of /proc/stat is not judged alone', () async {
      final bloc = await readTwice(
        const DeviceOverview(cpu: CpuInfo()),
        const DeviceOverview(
          cpu: CpuInfo(usagePercent: 12, usageSource: CpuUsageSource.stat),
        ),
      );
      expect(bloc.state.unavailable, {Reading.gpu});
    });

    test('a value arriving after the mark clears it for good', () async {
      final bloc = await readTwice(const DeviceOverview());
      expect(bloc.state.unavailable, {Reading.cpu, Reading.gpu});

      bloc.add(
        const DashboardReadingAdded(
          DeviceOverview(gpu: GpuInfo(usagePercent: 9)),
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.unavailable, {Reading.cpu});

      for (var i = 0; i < 3; i++) {
        bloc.add(const DashboardReadingAdded(DeviceOverview()));
        await pumpEventQueue();
      }
      expect(bloc.state.unavailable, {Reading.cpu});
    });

    test('history loaded after the live reads still clears the mark', () async {
      history
        ..stored.add(
          ReadingSample(
            at: t0.subtract(const Duration(minutes: 2)),
            values: const {Reading.gpu: 15},
          ),
        )
        ..gate = Completer<void>();
      final bloc = build()..add(const DashboardStarted());
      addTearDown(bloc.close);
      await pumpEventQueue();
      for (var i = 0; i < 2; i++) {
        clock = clock.add(const Duration(seconds: 2));
        bloc.add(const DashboardReadingAdded(DeviceOverview()));
        await pumpEventQueue();
      }
      expect(bloc.state.unavailable, {Reading.cpu, Reading.gpu});

      history.gate!.complete();
      await pumpEventQueue();
      expect(bloc.state.unavailable, {Reading.cpu});
    });

    test('a value on any read keeps the reading available', () async {
      final bloc = await readTwice(
        const DeviceOverview(
          cpu: CpuInfo(usagePercent: 30, usageSource: CpuUsageSource.frequency),
          gpu: GpuInfo(usagePercent: 12),
        ),
        const DeviceOverview(),
      );
      expect(bloc.state.unavailable, isEmpty);

      // Later reads without it do not take it back.
      bloc.add(const DashboardReadingAdded(DeviceOverview()));
      await pumpEventQueue();
      expect(bloc.state.unavailable, isEmpty);
    });

    test('a value in the stored history keeps the reading available', () async {
      history.stored.add(_cpu(t0.subtract(const Duration(minutes: 1)), 20));
      final bloc = build()..add(const DashboardStarted());
      addTearDown(bloc.close);
      await pumpEventQueue();
      for (var i = 0; i < 2; i++) {
        clock = clock.add(const Duration(seconds: 2));
        bloc.add(const DashboardReadingAdded(DeviceOverview()));
        await pumpEventQueue();
      }
      expect(bloc.state.unavailable, {Reading.gpu});
    });

    test('only the cpu and gpu are judged', () async {
      final bloc = await readTwice(
        const DeviceOverview(
          cpu: CpuInfo(usagePercent: 1),
          gpu: GpuInfo(usagePercent: 1),
        ),
      );
      expect(bloc.state.unavailable, isEmpty);
      expect(bloc.state.series[Reading.battery]!.current, isNull);
    });
  });

  blocTest<DashboardBloc, DashboardState>(
    'a live sample takes every reading from the overview',
    build: build,
    act: (b) => b.add(
      const DashboardReadingAdded(
        DeviceOverview(
          cpu: CpuInfo(usagePercent: 12),
          gpu: GpuInfo(usagePercent: 34),
          memory: MemoryInfo(totalBytes: 8000, availableBytes: 2000),
          battery: BatteryInfo(levelPercent: 56, temperatureC: 31),
          thermal: ThermalInfo(
            zones: [
              ThermalZone(name: 'battery', temperatureC: 33),
              ThermalZone(name: 'cpu-0', temperatureC: 47),
            ],
          ),
        ),
      ),
    ),
    verify: (b) {
      double? current(Reading r) => b.state.series[r]!.current;
      expect(current(Reading.cpu), 12);
      expect(current(Reading.gpu), 34);
      expect(current(Reading.ram), 75);
      expect(current(Reading.battery), 56);
      expect(current(Reading.cpuTemp), 47);
      // No thermal battery reading: the battery's own sensor is used.
      expect(current(Reading.batteryTemp), 31);
    },
  );

  blocTest<DashboardBloc, DashboardState>(
    'the thermal battery temperature wins over the battery one',
    build: build,
    act: (b) => b.add(
      const DashboardReadingAdded(
        DeviceOverview(
          battery: BatteryInfo(temperatureC: 31),
          thermal: ThermalInfo(batteryTemperatureC: 29),
        ),
      ),
    ),
    verify: (b) {
      expect(b.state.series[Reading.batteryTemp]!.current, 29);
    },
  );

  for (final (name, memory) in [
    ('zero total', const MemoryInfo(totalBytes: 0, availableBytes: 0)),
    ('no available', const MemoryInfo(totalBytes: 8000)),
    ('no total', const MemoryInfo(availableBytes: 2000)),
  ]) {
    blocTest<DashboardBloc, DashboardState>(
      'RAM with $name is a gap, not a value',
      build: build,
      act: (b) => b.add(DashboardReadingAdded(DeviceOverview(memory: memory))),
      verify: (b) {
        final ram = b.state.series[Reading.ram]!;
        expect(ram.current, isNull);
        expect(ram.points.every((p) => p == null), isTrue);
      },
    );
  }

  blocTest<DashboardBloc, DashboardState>(
    'a failing period read keeps the current period and still loads',
    setUp: () {
      prefs.failRead = true;
      history.stored.add(_cpu(t0.subtract(const Duration(seconds: 2)), 9));
    },
    build: build,
    act: (b) => b.add(const DashboardStarted()),
    verify: (b) {
      expect(b.state.period, DashboardPeriod.fiveMinutes);
      expect(b.state.series[Reading.cpu]!.current, 9);
      expect(history.started, 1);
    },
  );

  test('a failing history store keeps live data working', () async {
    history = _History(fail: true);
    final bloc = build();
    addTearDown(bloc.close);

    bloc.add(const DashboardStarted());
    await pumpEventQueue();
    expect(bloc.state.series.keys.toSet(), Reading.values.toSet());

    bloc
      ..add(DashboardReadingAdded(_cpuOverview(10)))
      ..add(const DashboardResumed());
    await pumpEventQueue();
    clock = clock.add(const Duration(seconds: 2));
    bloc.add(DashboardReadingAdded(_cpuOverview(20)));
    await pumpEventQueue();

    final cpu = bloc.state.series[Reading.cpu]!;
    expect(cpu.current, 20);
    expect(cpu.collecting, isFalse);
  });
}

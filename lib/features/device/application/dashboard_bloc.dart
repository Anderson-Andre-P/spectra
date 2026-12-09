import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/dashboard_period.dart';
import '../domain/entities/device_overview.dart';
import '../domain/entities/reading_sample.dart';
import '../domain/reading_history.dart';
import '../domain/usecases/read_dashboard_period.dart';
import '../domain/usecases/read_history.dart';
import '../domain/usecases/save_dashboard_period.dart';
import '../domain/usecases/start_history.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => const [];
}

/// The Home opened: read the saved period, start the background recording
/// and load what it stored.
final class DashboardStarted extends DashboardEvent {
  const DashboardStarted();
}

/// The app came back: load what was stored while it was away.
final class DashboardResumed extends DashboardEvent {
  const DashboardResumed();
}

/// A live overview was read.
final class DashboardReadingAdded extends DashboardEvent {
  const DashboardReadingAdded(this.overview);

  final DeviceOverview overview;

  @override
  List<Object?> get props => [overview];
}

/// The user picked another period.
final class DashboardPeriodChanged extends DashboardEvent {
  const DashboardPeriodChanged(this.period);

  final DashboardPeriod period;

  @override
  List<Object?> get props => [period];
}

/// The chosen period and, once started, a series for every [Reading].
final class DashboardState extends Equatable {
  const DashboardState({
    this.period = DashboardPeriod.fiveMinutes,
    this.series = const {},
  });

  final DashboardPeriod period;
  final Map<Reading, ReadingSeries> series;

  @override
  List<Object?> get props => [period, series];
}

/// The Home charts: stored history merged with live readings. A store that
/// cannot be read leaves the live readings working on their own.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required this.readPeriod,
    required this.savePeriod,
    required this.startHistory,
    required this.readHistory,
    this.now = DateTime.now,
  }) : super(const DashboardState()) {
    on<DashboardStarted>(_onStarted);
    on<DashboardResumed>(_onResumed);
    on<DashboardReadingAdded>(_onReadingAdded);
    on<DashboardPeriodChanged>(_onPeriodChanged);
  }

  final ReadDashboardPeriod readPeriod;
  final SaveDashboardPeriod savePeriod;
  final StartHistory startHistory;
  final ReadHistory readHistory;

  /// The clock; tests pass a fake one.
  final DateTime Function() now;

  final ReadingHistory _history = ReadingHistory();

  /// The time of the newest sample added, stored or live.
  DateTime? _newest;

  /// Whether the user picked a period since the bloc was built.
  var _periodChosen = false;

  Future<void> _onStarted(
    DashboardStarted event,
    Emitter<DashboardState> emit,
  ) async {
    final saved = await readPeriod(const NoParams());
    // A period the user picked while this was read wins over the saved one.
    if (saved case Success(:final value) when !_periodChosen) {
      emit(_build(value));
    }
    await startHistory(const NoParams());
    await _loadSince(_history.keep);
    emit(_build(state.period));
  }

  Future<void> _onResumed(
    DashboardResumed event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadSince(_history.keep, from: _newest);
    emit(_build(state.period));
  }

  void _onReadingAdded(
    DashboardReadingAdded event,
    Emitter<DashboardState> emit,
  ) {
    _add([_sample(event.overview, now())]);
    emit(_build(state.period));
  }

  Future<void> _onPeriodChanged(
    DashboardPeriodChanged event,
    Emitter<DashboardState> emit,
  ) async {
    _periodChosen = true;
    emit(_build(event.period));
    // A failed save only loses the choice for the next launch.
    await savePeriod(event.period);
  }

  /// Adds the stored samples at or after [from], else the last [window].
  Future<void> _loadSince(Duration window, {DateTime? from}) async {
    final since = from ?? now().subtract(window);
    final result = await readHistory(since);
    if (result case Success(:final value)) _add(value);
  }

  void _add(List<ReadingSample> samples) {
    if (samples.isEmpty) return;
    _history.addAll(samples);
    for (final s in samples) {
      final newest = _newest;
      if (newest == null || s.at.isAfter(newest)) _newest = s.at;
    }
  }

  DashboardState _build(DashboardPeriod period) {
    final at = now();
    return DashboardState(
      period: period,
      series: {
        for (final r in Reading.values) r: _history.series(r, period, at),
      },
    );
  }

  static ReadingSample _sample(DeviceOverview o, DateTime at) {
    final ram = o.memory?.usedRatio;
    return ReadingSample(
      at: at,
      values: {
        Reading.cpu: o.cpu?.usagePercent,
        Reading.gpu: o.gpu?.usagePercent,
        Reading.ram: ram == null ? null : ram * 100,
        Reading.battery: o.battery?.levelPercent,
        Reading.cpuTemp: o.thermal?.cpuTemperatureC,
        Reading.batteryTemp:
            o.thermal?.batteryTemperatureC ?? o.battery?.temperatureC,
      },
    );
  }
}

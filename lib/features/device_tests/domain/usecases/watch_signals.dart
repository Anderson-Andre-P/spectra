import '../entities/signal_readings.dart';
import '../repositories/test_signals_repository.dart';

/// GPS position and satellites while listened. Needs the location
/// permission. Stream errors are the caller's to handle.
final class WatchGps {
  const WatchGps(this._repository);

  final TestSignalsRepository _repository;

  Stream<GpsReading> call() => _repository.gps();
}

/// The signal of each SIM, now and on each change. Needs the phone
/// permission. Stream errors are the caller's to handle.
final class WatchSimSignals {
  const WatchSimSignals(this._repository);

  final TestSignalsRepository _repository;

  Stream<List<SimSignal>> call() => _repository.simSignals();
}

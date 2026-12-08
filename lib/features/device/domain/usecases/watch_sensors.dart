import '../entities/sensors_info.dart';
import '../repositories/device_repository.dart';

/// The live sensor readings. Errors surface on the stream.
final class WatchSensors {
  const WatchSensors(this._repository);

  final DeviceRepository _repository;

  Stream<SensorReadings> call() => _repository.watchSensors();
}

import '../../../core/platform/device_channel.dart';
import '../domain/entities/reading_sample.dart';
import '../domain/repositories/history_repository.dart';
import 'models/reading_sample_model.dart';

/// [HistoryRepository] over the native [DeviceChannel].
final class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this._channel);

  final DeviceChannel _channel;

  @override
  Future<List<ReadingSample>> since(DateTime t) async => [
    for (final raw in await _channel.history(t)) ?readingSampleFromMap(raw),
  ];

  @override
  Future<void> start() async {
    if (await _channel.historyEnabled()) await _channel.startHistory();
  }
}

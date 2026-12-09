import '../../../core/platform/device_channel.dart';
import '../domain/repositories/background_history_repository.dart';

/// [BackgroundHistoryRepository] over the history calls of [DeviceChannel].
final class BackgroundHistoryRepositoryImpl
    implements BackgroundHistoryRepository {
  const BackgroundHistoryRepositoryImpl(this._channel);

  final DeviceChannel _channel;

  @override
  Future<bool> isEnabled() => _channel.historyEnabled();

  @override
  Future<void> setEnabled(bool enabled) async {
    await _channel.setHistoryEnabled(enabled);
    if (enabled) {
      await _channel.startHistory();
    } else {
      await _channel.stopHistory();
    }
  }
}

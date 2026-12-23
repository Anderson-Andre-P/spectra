import '../../domain/entities/network_info.dart';
import 'map_reader.dart';

/// Builds a [NetworkInfo] from the native `network` section.
NetworkInfo networkFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  final wifi = m.map('wifi');
  final cell = m.map('cellular');
  return NetworkInfo(
    isOnline: m.boolean('isOnline'),
    wifi: raw['wifi'] is Map
        ? WifiLink(
            ssid: wifi.str('ssid'),
            rssiDbm: wifi.integer('rssiDbm'),
            linkSpeedMbps: wifi.integer('linkSpeedMbps'),
            frequencyMhz: wifi.integer('frequencyMhz'),
            channel: wifi.integer('channel'),
            standard: wifi.str('standard'),
            localIp: wifi.str('localIp'),
            ipv6: wifi.str('ipv6'),
            gateway: wifi.str('gateway'),
            dns: wifi.str('dns'),
          )
        : null,
    cellular: raw['cellular'] is Map
        ? CellularLink(
            carrier: cell.str('carrier'),
            technology: cell.str('technology'),
            signalDbm: cell.integer('signalDbm'),
          )
        : null,
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/thermal_model.dart';

void main() {
  final t = thermalFromMap({
    'status': 'none',
    'isThrottling': false,
    'batteryTemperatureC': 31.4,
    'zones': [
      {'name': 'cpu-big', 'temperatureC': 41.0},
      {'name': 'cpu-little', 'temperatureC': 36.0},
      {'name': 'gpu', 'temperatureC': 38.0},
      {'name': 'skin', 'temperatureC': 34.0},
      {'name': 'broken'},
    ],
  });

  test('keeps only zones with a name and a temperature', () {
    expect(t.zones, hasLength(4));
    expect(t.zoneCount, 4);
  });

  test('finds the zone for each part, the hottest of a kind', () {
    expect(t.cpuTemperatureC, 41);
    expect(t.gpuTemperatureC, 38);
    expect(t.skinTemperatureC, 34);
  });

  test('the cpu falls back to the hottest zone', () {
    final only = thermalFromMap({
      'zones': [
        {'name': 'modem', 'temperatureC': 30.0},
        {'name': 'pa', 'temperatureC': 44.0},
      ],
    });
    expect(only.cpuTemperatureC, 44);
    expect(only.gpuTemperatureC, isNull);
  });

  test('no zones gives no temperatures', () {
    final e = thermalFromMap({});
    expect(e.cpuTemperatureC, isNull);
    expect(e.zoneCount, isNull);
  });

  test('reads the thermal headroom', () {
    expect(thermalFromMap({'headroom': 0.62}).headroom, closeTo(.62, .001));
    expect(thermalFromMap({}).headroom, isNull);
  });
}

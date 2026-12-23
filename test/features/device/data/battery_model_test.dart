import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/battery_model.dart';

void main() {
  test('parses the battery section', () {
    final b = batteryFromMap({
      'levelPercent': 82,
      'status': 'discharging',
      'voltageMv': 4120,
      'currentUa': -1240000,
      'temperatureC': 31.4,
    });
    expect(b.levelPercent, 82);
    expect(b.status, 'discharging');
    expect(b.temperatureC, 31.4);
  });

  test('power ignores the sign of the current', () {
    final b = batteryFromMap({'voltageMv': 4000, 'currentUa': -1250000});
    expect(b.powerWatts, closeTo(5, .001));
  });

  test('health is the full charge against the design capacity', () {
    final b = batteryFromMap({
      'chargeFullUah': 4747000,
      'designCapacityMah': 5050,
    });
    expect(b.currentCapacityMah, 4747);
    expect(b.healthPercent, closeTo(94, .1));
  });

  test('unknown values stay null', () {
    final b = batteryFromMap({});
    expect(b.powerWatts, isNull);
    expect(b.healthPercent, isNull);
  });

  test('the battery reports its own health and the time to full', () {
    final b = batteryFromMap({
      'chargeFullUah': 4000000,
      'designCapacityMah': 5000,
      'stateOfHealthPercent': 91,
      'chargeTimeRemainingMs': 5400000,
    });
    expect(b.healthPercent, 91);
    expect(b.chargeTimeRemainingMs, 5400000);
    expect(batteryFromMap({}).stateOfHealthPercent, isNull);
  });
}

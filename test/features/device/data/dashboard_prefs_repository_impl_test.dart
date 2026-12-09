import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spectra/features/device/data/dashboard_prefs_repository_impl.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  test('reads five minutes when nothing is saved', () async {
    final repo = DashboardPrefsRepositoryImpl(await _prefs({}));

    expect(repo.readPeriod(), DashboardPeriod.fiveMinutes);
  });

  test('reads an unknown value as five minutes', () async {
    final repo = DashboardPrefsRepositoryImpl(
      await _prefs({DashboardPrefsRepositoryImpl.periodKey: 'twoDays'}),
    );

    expect(repo.readPeriod(), DashboardPeriod.fiveMinutes);
  });

  test('saves the period by name and reads it back', () async {
    final prefs = await _prefs({});
    final repo = DashboardPrefsRepositoryImpl(prefs);

    await repo.savePeriod(DashboardPeriod.oneHour);

    expect(prefs.getString('dashboard.period'), 'oneHour');
    expect(repo.readPeriod(), DashboardPeriod.oneHour);
  });

  test('reads every period back', () async {
    for (final p in DashboardPeriod.values) {
      final repo = DashboardPrefsRepositoryImpl(
        await _prefs({DashboardPrefsRepositoryImpl.periodKey: p.name}),
      );
      expect(repo.readPeriod(), p);
    }
  });
}

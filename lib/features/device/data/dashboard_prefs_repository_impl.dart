import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/dashboard_period.dart';
import '../domain/repositories/dashboard_prefs_repository.dart';

/// Keeps the dashboard period in [SharedPreferences] as the enum `name`. A
/// missing or unknown value reads as five minutes.
final class DashboardPrefsRepositoryImpl implements DashboardPrefsRepository {
  const DashboardPrefsRepositoryImpl(this._prefs);

  static const periodKey = 'dashboard.period';
  static const _fallback = DashboardPeriod.fiveMinutes;

  final SharedPreferences _prefs;

  @override
  DashboardPeriod readPeriod() {
    final Object? raw = _prefs.get(periodKey);
    for (final p in DashboardPeriod.values) {
      if (p.name == raw) return p;
    }
    return _fallback;
  }

  @override
  Future<void> savePeriod(DashboardPeriod period) =>
      _prefs.setString(periodKey, period.name);
}

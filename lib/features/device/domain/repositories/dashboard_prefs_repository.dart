import '../entities/dashboard_period.dart';

/// The Home dashboard's saved choices. [readPeriod] is synchronous because
/// the store is loaded before the app starts.
abstract interface class DashboardPrefsRepository {
  DashboardPeriod readPeriod();

  Future<void> savePeriod(DashboardPeriod period);
}

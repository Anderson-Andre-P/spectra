import '../domain/entities/dashboard_period.dart';
import 'dashboard_strings.dart';

/// [DashboardStrings] in American English.
final class DashboardStringsEn extends DashboardStrings {
  const DashboardStringsEn();

  @override
  String get now => 'now';
  @override
  String get collecting => 'Collecting data…';
  @override
  String get unavailableHere => 'Not available on this device';
  @override
  String range(String min, String max) => 'min. $min · max. $max';
  @override
  String storageCaption(String total, String free) => 'of $total · $free free';
  @override
  String get internalStorage => 'Internal';
  @override
  String get noSdCard => 'No SD card';
  @override
  String chartSemantics(String title, String value, DashboardPeriod p) =>
      '$title, $value, last ${DashboardStrings.period(p)}';
}

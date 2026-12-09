import '../domain/entities/dashboard_period.dart';
import 'dashboard_strings.dart';

/// [DashboardStrings] in Spanish.
final class DashboardStringsEs extends DashboardStrings {
  const DashboardStringsEs();

  @override
  String get now => 'ahora';
  @override
  String get collecting => 'Recopilando datos…';
  @override
  String get unavailableHere => 'No disponible en este dispositivo';
  @override
  String range(String min, String max) => 'mín. $min · máx. $max';
  @override
  String storageCaption(String total, String free) =>
      'de $total · $free libres';
  @override
  String get internalStorage => 'Interno';
  @override
  String get noSdCard => 'Sin tarjeta SD';
  @override
  String chartSemantics(String title, String value, DashboardPeriod p) =>
      '$title, $value, últimos ${DashboardStrings.period(p)}';
}

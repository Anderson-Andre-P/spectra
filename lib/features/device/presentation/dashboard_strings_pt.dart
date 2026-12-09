import '../domain/entities/dashboard_period.dart';
import 'dashboard_strings.dart';

/// [DashboardStrings] in Brazilian Portuguese.
final class DashboardStringsPt extends DashboardStrings {
  const DashboardStringsPt();

  @override
  String get now => 'agora';
  @override
  String get collecting => 'Coletando dados…';
  @override
  String get unavailableHere => 'Indisponível neste aparelho';
  @override
  String range(String min, String max) => 'mín. $min · máx. $max';
  @override
  String storageCaption(String total, String free) =>
      'de $total · $free livres';
  @override
  String get internalStorage => 'Interno';
  @override
  String get noSdCard => 'Sem cartão SD';
  @override
  String chartSemantics(String title, String value, DashboardPeriod p) =>
      '$title, $value, últimos ${DashboardStrings.period(p)}';
}

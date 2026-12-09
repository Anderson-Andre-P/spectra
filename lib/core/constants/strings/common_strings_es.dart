import 'common_strings.dart';

/// [CommonStrings] in Spanish.
class CommonStringsEs extends CommonStrings {
  const CommonStringsEs();

  @override
  String get back => 'Volver';

  @override
  String errorCode(String code) => 'Si persiste, informa el código $code.';

  @override
  String get unexpectedFailure => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get unavailableFailure =>
      'Este dato no está disponible en este teléfono.';
}

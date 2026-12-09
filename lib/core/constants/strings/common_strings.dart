/// User-facing strings shared by `core/widgets` and every feature.
/// Feature-specific copy lives in each feature's own `*_strings.dart`.
abstract final class CommonStrings {
  static const back = 'Voltar';
  static String errorCode(String code) =>
      'Se persistir, informe o código $code.';
}

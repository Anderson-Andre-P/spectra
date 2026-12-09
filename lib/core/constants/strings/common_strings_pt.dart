import 'common_strings.dart';

/// [CommonStrings] in Brazilian Portuguese.
class CommonStringsPt extends CommonStrings {
  const CommonStringsPt();

  @override
  String get back => 'Voltar';

  @override
  String errorCode(String code) => 'Se persistir, informe o código $code.';

  @override
  String get unexpectedFailure => 'Algo deu errado. Tente de novo.';

  @override
  String get unavailableFailure =>
      'Este dado não está disponível neste aparelho.';
}

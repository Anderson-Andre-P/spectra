import 'about_strings.dart';

/// [AboutStrings] in Brazilian Portuguese.
class AboutStringsPt extends AboutStrings {
  const AboutStringsPt();

  @override
  String get title => 'Sobre';

  @override
  String get description =>
      'O Spectra mostra o que há dentro do seu celular: processador, '
      'memória, armazenamento, bateria, tela, câmeras, sensores, rede e '
      'sistema, com leituras reais do aparelho.';

  @override
  String get privacyNote =>
      'Todas as leituras ficam no seu aparelho. O app não tem conta, não '
      'usa servidor e não envia dados para fora do celular.';

  @override
  String get versionLabel => 'Versão';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataLabel => 'Dados';

  @override
  String get dataValue => 'Somente neste aparelho';

  @override
  String get serverLabel => 'Servidor';

  @override
  String get serverValue => 'Nenhum';

  @override
  String get developerLabel => 'Desenvolvedor';

  @override
  String get licenses => 'Licenças de código aberto';

  @override
  String get contactSection => 'Contato';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get cannotOpen => 'Nenhum app disponível para abrir isso.';

  @override
  String versionLine(String version) => '${AboutStrings.appName} v$version';

  @override
  String buildLine(String build) => 'Build $build';
}

import 'package:material_ui/material_ui.dart';

import '../application/faq_item.dart';
import 'help_strings.dart';

/// [HelpStrings] in Brazilian Portuguese.
class HelpStringsPt extends HelpStrings {
  const HelpStringsPt();

  @override
  String get title => 'Central de ajuda';

  @override
  String get heading => 'Como podemos ajudar?';

  @override
  String get subtitle =>
      'Respostas às dúvidas mais comuns. Toque em uma pergunta para ler.';

  @override
  String get searchHint => 'Buscar na ajuda';

  @override
  String get sectionTitle => 'Perguntas frequentes';

  @override
  String get expandAll => 'Expandir tudo';

  @override
  String get collapseAll => 'Recolher tudo';

  @override
  String get emptyTitle => 'Nada encontrado';

  @override
  String get emptyMessage =>
      'Tente outras palavras ou fale com o desenvolvedor.';

  @override
  String get contactTitle => 'Ainda com dúvida?';

  @override
  String get contactBody => 'Fale com o desenvolvedor por e-mail.';

  @override
  String get contactButton => 'Contato';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get cannotOpen => 'Nenhum app disponível para abrir isso.';

  @override
  List<FaqItem> get faq => const [
    FaqItem(
      id: 'dash',
      icon: Icons.help_outline,
      keywords: ['traço', 'indisponível', 'sem valor'],
      question: 'Por que alguns valores aparecem como “—”?',
      answer:
          'Nem todo aparelho informa todas as leituras. Quando o Android ou o '
          'fabricante não fornece um valor, o Spectra mostra “—” em vez de '
          'inventar um número.',
    ),
    FaqItem(
      id: 'location',
      icon: Icons.location_on,
      keywords: ['permissão', 'localização', 'wi-fi', 'gps'],
      question: 'Por que o app pede acesso à localização?',
      answer:
          'O Android só mostra o nome da rede Wi-Fi a apps com acesso à '
          'localização. O Spectra usa esse acesso apenas para ler o nome da '
          'rede, no seu aparelho. Nada é enviado para fora do celular.',
    ),
    FaqItem(
      id: 'phone',
      icon: Icons.smartphone,
      keywords: ['permissão', 'telefone', 'operadora', 'rede móvel'],
      question: 'Por que o app pede acesso ao telefone?',
      answer:
          'Para mostrar o tipo de rede móvel (2G, 3G, 4G ou 5G), o Android '
          'exige a permissão de telefone. O Spectra não lê chamadas, '
          'contatos nem o seu número.',
    ),
    FaqItem(
      id: 'data',
      icon: Icons.cloud_off,
      keywords: ['privacidade', 'servidor', 'conta'],
      question: 'Meus dados são enviados para algum lugar?',
      answer:
          'Não. O Spectra não tem conta nem servidor; todas as leituras '
          'ficam no seu aparelho.',
    ),
    FaqItem(
      id: 'accuracy',
      icon: Icons.trending_up,
      keywords: ['precisão', 'estimativa'],
      question: 'As leituras são precisas?',
      answer:
          'Elas vêm direto do Android e do fabricante. Alguns valores são '
          'estimativas ou mudam a cada segundo, como temperatura e '
          'frequência da CPU.',
    ),
    FaqItem(
      id: 'appearance',
      icon: Icons.settings,
      keywords: ['tema', 'idioma', 'língua', 'escuro', 'claro'],
      question: 'Como mudo o tema ou o idioma?',
      answer:
          'Em Configurações, escolha o tema (Claro, Escuro ou Sistema) e '
          'toque em Idioma para trocar a língua do app.',
    ),
    FaqItem(
      id: 'history',
      icon: Icons.history,
      keywords: ['histórico', 'segundo plano', 'notificação', 'gráfico'],
      question: 'O que é o histórico em segundo plano?',
      answer:
          'No Android, o Spectra registra CPU, GPU, memória, bateria e '
          'temperaturas a cada 10 segundos e guarda os últimos 70 minutos, '
          'só no seu aparelho, para os gráficos da tela inicial. Uma '
          'notificação avisa que o registro está ativo e tem o botão Parar. '
          'Você liga ou desliga em Configurações, em Dados.',
    ),
    FaqItem(
      id: 'ios',
      icon: Icons.info,
      keywords: ['iphone', 'apple'],
      question: 'Por que o iPhone mostra menos informações?',
      answer:
          'O iOS libera menos dados do hardware para os apps. Por isso, no '
          'iPhone, várias leituras aparecem como “—”.',
    ),
  ];
}

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/contact.dart';
import 'legal_document.dart';
import 'legal_strings.dart';

/// [LegalStrings] in Brazilian Portuguese.
class LegalStringsPt extends LegalStrings {
  const LegalStringsPt();

  static const _meta = 'Versão 1.0 · Em vigor desde 9 de dezembro de 2026';
  static const _footer = '© 2026 ${Contact.owner}';

  @override
  LegalDocument get terms => const LegalDocument(
    title: 'Termos de uso e condições',
    meta: _meta,
    intro:
        'Estes termos regem o uso do Spectra. Ao instalar e usar o app, você '
        'concorda com eles.',
    summaryTitle: 'Em resumo',
    summary: [
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Tudo fica no aparelho',
        body: 'O Spectra lê dados do hardware e do sistema só no seu celular.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Sem conta e sem servidor',
        body: 'Não há cadastro, anúncios nem análise de uso.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Leituras informativas',
        body: 'Alguns valores podem variar ou não existir em certos aparelhos.',
      ),
    ],
    sections: [
      LegalSection(
        title: 'Aceite destes termos',
        body:
            'Ao instalar ou usar o Spectra, você concorda com estes termos. '
            'Se não concordar, desinstale o app.',
      ),
      LegalSection(
        title: 'O que o Spectra faz',
        body:
            'O Spectra mostra informações do seu aparelho: hardware, sensores '
            'e sistema. Ele só lê dados; não altera nenhuma configuração do '
            'celular.',
      ),
      LegalSection(
        title: 'Uso permitido',
        body:
            'Use o app para fins pessoais e informativos. Não copie, modifique '
            'nem redistribua o app sem autorização.',
      ),
      LegalSection(
        title: 'Precisão das leituras',
        body:
            'As leituras vêm do Android e do fabricante. Podem variar ou não '
            'existir em alguns aparelhos; quando um valor não existe, o app '
            'mostra “—”.',
      ),
      LegalSection(
        title: 'Permissões',
        body:
            'Algumas leituras pedem acesso à localização ou ao telefone. O app '
            'explica o motivo antes de pedir, e você pode negar ou revogar o '
            'acesso nas configurações do sistema.',
      ),
      LegalSection(
        title: 'Sem conta e sem servidor',
        body:
            'O Spectra não tem cadastro, login nem servidor. Nenhuma leitura '
            'sai do seu aparelho.',
      ),
      LegalSection(
        title: 'Propriedade intelectual',
        body:
            'O app, o nome Spectra e a interface pertencem a ${Contact.owner}. '
            'Bibliotecas de terceiros seguem as próprias licenças, listadas '
            'em Sobre.',
      ),
      LegalSection(
        title: 'Limitação de responsabilidade',
        body:
            'O app é oferecido como está. Não há garantia de que toda leitura '
            'esteja disponível ou exata, nem responsabilidade por decisões '
            'tomadas com base nelas.',
      ),
      LegalSection(
        title: 'Mudanças nestes termos',
        body:
            'Estes termos podem ser atualizados. A versão em vigor e a data '
            'ficam sempre no topo desta tela.',
      ),
      LegalSection(
        title: 'Contato',
        body: 'Dúvidas sobre estes termos? Escreva para ${Contact.email}.',
      ),
    ],
    questionsTitle: 'Dúvidas sobre estes termos?',
    questionsLink: 'Fale com a gente pela Central de ajuda.',
    footer: _footer,
  );

  @override
  LegalDocument get privacy => const LegalDocument(
    title: 'Política de privacidade',
    meta: _meta,
    intro:
        'Esta política explica quais dados o Spectra lê, por que e o que '
        'acontece com eles. Em uma frase: nada sai do seu aparelho.',
    summaryTitle: 'Em resumo',
    summary: [
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Nada sai do celular',
        body: 'As leituras são feitas e exibidas só no seu aparelho.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Nenhuma coleta',
        body: 'Sem conta, sem anúncios e sem análise de uso.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Você decide',
        body: 'Permissões são opcionais e podem ser revogadas quando quiser.',
      ),
    ],
    sections: [
      LegalSection(
        title: 'Quem é o responsável',
        body:
            'O Spectra é desenvolvido e mantido por ${Contact.owner}, '
            'responsável por esta política. Contato: ${Contact.email}.',
      ),
      LegalSection(
        title: 'Dados que o app lê',
        body:
            'Informações do aparelho, como processador, memória, '
            'armazenamento, bateria, tela, câmeras, sensores, rede e sistema. '
            'A leitura acontece no aparelho, enquanto você usa o app e, no '
            'Android com o histórico em segundo plano ligado, a cada 10 '
            'segundos mesmo com o app fechado.',
      ),
      LegalSection(
        title: 'Dados que o app não coleta',
        body:
            'O Spectra não coleta nome, e-mail, contatos, mensagens, '
            'chamadas, fotos nem localização. Não há conta, anúncios nem '
            'ferramentas de análise.',
      ),
      LegalSection(
        title: 'Permissões e por quê',
        body:
            'Localização: o Android só informa o nome da rede Wi-Fi a apps com '
            'esse acesso. Telefone: necessário para mostrar o tipo de rede '
            'móvel (2G a 5G). As duas são opcionais.',
      ),
      LegalSection(
        title: 'Armazenamento',
        body:
            'O app guarda no aparelho suas preferências, como tema e idioma. '
            'No Android, o histórico em segundo plano registra CPU, GPU, '
            'memória, bateria e temperaturas a cada 10 segundos e guarda os '
            'últimos 70 minutos em um arquivo privado do app, que nenhum '
            'outro app lê e que nunca sai do celular. Você pode desligá-lo em '
            'Configurações, em Dados, ou pelo botão Parar da notificação. No '
            'iPhone não há histórico. Tudo é apagado quando você desinstala o '
            'app.',
      ),
      LegalSection(
        title: 'Compartilhamento',
        body:
            'Nenhum dado é enviado, vendido ou compartilhado com terceiros. O '
            'app não se comunica com servidores.',
      ),
      LegalSection(
        title: 'Crianças',
        body:
            'O app não é direcionado a crianças e não coleta dados de '
            'ninguém, de qualquer idade.',
      ),
      LegalSection(
        title: 'Seus direitos',
        body:
            'Você pode negar ou revogar permissões a qualquer momento nas '
            'configurações do sistema e apagar as preferências desinstalando '
            'o app.',
      ),
      LegalSection(
        title: 'Mudanças',
        body:
            'Se esta política mudar, a nova versão e a data aparecem no topo '
            'desta tela.',
      ),
      LegalSection(
        title: 'Contato',
        body: 'Dúvidas sobre privacidade? Escreva para ${Contact.email}.',
      ),
    ],
    questionsTitle: 'Dúvidas sobre esta política?',
    questionsLink: 'Fale com a gente pela Central de ajuda.',
    footer: _footer,
  );
}

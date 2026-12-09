<!---
Titulo: Spectra
Nome do repositório: spectra
Data do upload: 08.12.26
Cor do badge: 004AC6
-->

<h1 align="center" id="top">Spectra</h1>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/spectra">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white&link=https://github.com/Anderson-Andre-P" />
  </a>
  <a href="https://www.linkedin.com/in/anderson-andre-pereira/">
    <img alt="Anderson André" src="https://img.shields.io/badge/-Anderson%20André-004AC6?style=for-the-badge&logo=Linkedin&logoColor=white" />
  </a>
  <img alt="Repository size" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/spectra?style=for-the-badge&label=Repo%20Size:&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <img alt="Upload date" src="https://img.shields.io/badge/spectra-08.12.26-004AC6?style=for-the-badge&labelColor=004AC6">
  <img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/spectra?style=for-the-badge&label=last%20commit:&labelColor=004AC6&color=004AC6">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <a href="#sobre">Sobre</a> &#xa0; | &#xa0;
  <a href="#tecnologias">Tecnologias</a> &#xa0; | &#xa0;
  <a href="#como-contribuir">Como Contribuir</a> &#xa0; | &#xa0;
  <a href="#executando-o-projeto">Executando o Projeto</a> &#xa0; | &#xa0;
  <a href="#licen%C3%A7a">Licença</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Autor</a>
</p>

<p align="center"><a href="README.md">English</a> &#xa0; | &#xa0; <b>Português (Brasil)</b></p>

## Demo

As capturas de tela estão a caminho. O design está sendo recolorido agora,
então as imagens entram quando ele estiver final.

## Sobre

O Spectra mostra o que há dentro do seu celular. Ele lê o hardware e o
sistema direto do Android, em detalhe, e desenha os valores ao vivo em
gráficos: CPU e seus núcleos, GPU, memória, armazenamento, bateria, tela,
câmeras, estado térmico, sensores, rede, conexões sem fio e os apps
instalados.

As leituras são reais. Um coletor em Kotlin, atrás de um canal de plataforma,
pede cada valor ao Android; quando o celular não fornece um valor, o app
mostra "—" em vez de inventar um número.

- **Painel ao vivo.** A aba inicial traça gráficos do aparelho em um período
  de 1 min, 5 min, 30 min ou 1 h.
- **Histórico em segundo plano.** Um serviço em primeiro plano do Android
  guarda o histórico com o app fechado. Ele liga e desliga em
  **Configurações › Dados**, e a notificação tem um botão **Parar**.
- **Sem conta e sem backend.** Nada sai do celular.

O app está em português (Brasil), inglês (EUA) e espanhol, e tem tema claro e
escuro.

#### Como funciona

```mermaid
flowchart LR
  A[Bloc no app] --> B[Usecase<br/>retorna um Result]
  B --> C[DeviceRepository]
  C --> D[DeviceChannel<br/>MethodChannel]
  D --> E[Coletores Kotlin<br/>app.spectra.device]
  E --> F[APIs do Android]
  G[HistoryService<br/>serviço em primeiro plano] --> H[HistoryStore]
  H --> D
```

O lado Dart nunca chama o Android direto: `core/platform/device_channel.dart`
é a única porta, e o contrato com o lado Kotlin está escrito em
[docs/native-contract.md](docs/native-contract.md). Cada área do celular tem
seu coletor (`CpuCollector`, `BatteryCollector`, `CameraCollector` e assim por
diante) e um fluxo ao vivo para os sensores (`SensorStream`). Os usecases
nunca lançam exceção: retornam um `Result`, e o repositório converte as
exceções em falhas tipadas que o Bloc mostra.

O app abre em uma splash com a marca, depois quatro abas:

| Aba | O que mostra |
| --- | --- |
| **Início** | O painel com gráficos ao vivo |
| **Hardware** | Os componentes do celular |
| **Sensores** | Os sensores, ao vivo |
| **Sistema** | O software, a rede e as verificações |

#### Funcionalidades Implementadas

| Seção | O que faz |
| --- | --- |
| **Início** | Painel com gráficos ao vivo e período de 1 min / 5 min / 30 min / 1 h; aviso para ligar as notificações do histórico |
| **Hardware** | CPU e seus núcleos, GPU, memória, armazenamento, bateria, tela, câmeras e térmico |
| **Sensores** | Os sensores do celular, atualizados ao vivo |
| **Sistema** | Software, dispositivo, rede, conexões sem fio, apps instalados e verificações de recursos |
| **Histórico** | Guardado por um serviço em primeiro plano do Android, com uma notificação que tem o botão "Parar" |
| **Ajustes** | Tema (Claro, Escuro ou Sistema), idioma (pt-BR, en-US ou es), histórico em segundo plano, Termos, Privacidade, Central de ajuda (FAQ com busca e contato) e Sobre |

#### Limites

- Uma leitura que o celular não fornece aparece como "—".
- O iOS ainda não tem lado nativo: o app mostra o estado indisponível e não
  tem histórico em segundo plano.
- O histórico em segundo plano pausa nos intervalos em que o Android coloca o
  celular em Doze ou a tela está apagada.
- O serviço do histórico usa um serviço em primeiro plano `specialUse`, que
  precisa de uma declaração na Google Play antes de um lançamento.
- Em versões recentes do Android, o SELinux bloqueia alguns arquivos do sysfs,
  então alguns valores ficam indisponíveis.
- Não há backend: nada sai do celular.

#### Principais Conquistas

- [x] Leituras reais por um canal Kotlin, com "—" quando o celular não fornece
- [x] Painel ao vivo com gráficos e quatro períodos
- [x] Histórico mantido em segundo plano por um serviço em primeiro plano
- [x] Clean Architecture por feature, com Bloc como único gerenciador de estado
- [x] Temas claro e escuro, em três idiomas
- [x] Central de ajuda com FAQ pesquisável
- [ ] Testes em aparelhos reais
- [ ] Lado nativo do iOS
- [ ] Primeiro lançamento em uma loja

## Tecnologias

O projeto foi desenvolvido com as seguintes tecnologias e ferramentas:

### Mobile

- [Flutter](https://flutter.dev/) (3.47.2, fixado com o [FVM](https://fvm.app/))
- [Dart](https://dart.dev/)
- [Kotlin](https://kotlinlang.org/) (os coletores e o serviço do histórico)

### Arquitetura

Clean Architecture por feature: o domínio é Dart puro, o Bloc é o único
gerenciador de estado, e o Kotlin entra só no que o Dart não consegue fazer.

- [flutter_bloc](https://pub.dev/packages/flutter_bloc)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Plataforma e UI

- [fl_chart](https://pub.dev/packages/fl_chart)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [permission_handler](https://pub.dev/packages/permission_handler)
- [url_launcher](https://pub.dev/packages/url_launcher)
- [flutter_screenutil_plus](https://pub.dev/packages/flutter_screenutil_plus)
- [flutter_svg](https://pub.dev/packages/flutter_svg)
- [intl](https://pub.dev/packages/intl)
- [material_ui](https://pub.dev/packages/material_ui)
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) e [flutter_native_splash](https://pub.dev/packages/flutter_native_splash)
- Fonte [Inter](https://rsms.me/inter/)

### Teste

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)

## Como Contribuir

Se você quiser contribuir com o projeto, siga estes passos:

#### Passo 1

Clone o repositório para a sua máquina com o código abaixo.

```bash
git clone https://github.com/Anderson-Andre-P/spectra.git
```

#### Passo 2

Crie uma nova branch com um nome descritivo para a sua contribuição.

```bash
git checkout -b minha-feature
```

#### Passo 3

Implemente suas modificações ou adições. As regras do código estão em
[CLAUDE.md](CLAUDE.md); o contrato com o lado Kotlin está em
[docs/native-contract.md](docs/native-contract.md). Um texto novo para o
usuário vai para o `*_strings.dart` da feature, nunca direto em um widget.

#### Passo 4

Faça os testes necessários para garantir que suas mudanças funcionam.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
```

#### Passo 5

Faça o commit das suas mudanças e envie para o repositório. As mensagens são
em inglês, no formato `type(scope): message`. O hook `commit-msg` confere.

```bash
git config core.hooksPath .githooks
git commit -m "feat(device): add my feature"
```

#### Passo 6

Abra um pull request neste repositório, descrevendo suas mudanças e dando mais informações se for preciso.

Depois que o pull request for aceito, você pode apagar a sua branch.

## Executando o Projeto

### Desenvolvendo

A versão do Flutter está fixada em `.fvmrc` (3.47.2), então use o
[FVM](https://fvm.app/). Você também precisa do Android SDK e de um aparelho
ou emulador Android.

```bash
# Clonando o repositório
$ git clone https://github.com/Anderson-Andre-P/spectra.git

# Entrando na pasta do projeto
$ cd spectra

# Instalando a versão fixada do Flutter
$ fvm install

# Instalando as dependências
$ fvm flutter pub get

# Ativando o hook de commit
$ git config core.hooksPath .githooks

# Executando o projeto (argumentos extras vão para o flutter run, ex.: -d <device>)
$ bash scripts/run.sh
```

Os scripts chamam `flutter`; se ele não estiver no seu path, rode com o do
FVM, por exemplo `fvm flutter run`.

### Gerando builds

```bash
# APK ou App Bundle de release
$ bash scripts/build.sh apk
$ bash scripts/build.sh appbundle
```

O `bash scripts/build.sh ipa` existe para o iOS, mas o app ainda não tem lado
nativo no iOS.

### Ícone e splash

As fontes estão em `assets/images/`; as configurações estão em
`flutter_launcher_icons.yaml` e `pubspec.yaml`. Para gerar de novo:

```bash
$ fvm dart run flutter_launcher_icons
$ fvm dart run flutter_native_splash:create
```

## Contato

Se você tiver dúvidas ou sugestões sobre o projeto, abra uma
[issue](https://github.com/Anderson-Andre-P/spectra/issues) ou entre em contato. Obrigado pelo
interesse e pelo apoio ao projeto!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE.md](LICENSE.md)
para mais detalhes. A fonte Inter é distribuída sob a licença própria dela.

<a href="#top">Voltar ao topo</a>

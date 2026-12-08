<!---
Titulo: Flutter App Template
Nome do repositório: flutter_app_template
Data do upload: 10.11.26
Cor do badge: 004AC6
-->

<h1 align="center" id="top">Flutter App Template</h1>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/flutter_app_template">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white&link=https://github.com/Anderson-Andre-P" />
  </a>
  <a href="https://www.linkedin.com/in/anderson-andre-pereira/">
    <img alt="Anderson André" src="https://img.shields.io/badge/-Anderson%20André-004AC6?style=for-the-badge&logo=Linkedin&logoColor=white" />
  </a>
  <img alt="Repository size" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/flutter_app_template?style=for-the-badge&label=Repo%20Size:&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <img alt="Upload date" src="https://img.shields.io/badge/flutter__app__template-10.11.26-004AC6?style=for-the-badge&labelColor=004AC6">
  <img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/flutter_app_template?style=for-the-badge&label=last%20commit:&labelColor=004AC6&color=004AC6">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <a href="#sobre">Sobre</a> &#xa0; | &#xa0;
  <a href="#tecnologias">Tecnologias</a> &#xa0; | &#xa0;
  <a href="#como-contribuir">Como Contribuir</a> &#xa0; | &#xa0;
  <a href="#executando-o-projeto">Executando o Projeto</a> &#xa0; | &#xa0;
  <a href="#licença">Licença</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Autor</a>
</p>

<p align="center"><a href="README.md">English</a> &#xa0; | &#xa0; <b>Português (Brasil)</b></p>

## Sobre

Todo app Flutter novo começa com a mesma semana de trabalho: pastas, injeção
de dependências, rotas, tratamento de erros, armazenamento, cliente HTTP,
tema, widgets base, testes e regras de lint. Refeito a cada app, também sai
um pouco diferente a cada vez. Este template elimina essa semana. Ele é o
ponto de partida dos apps Flutter do autor (Android e iOS): um app novo nasce
dele e só escreve as próprias telas.

O que o diferencia de um `flutter create` simples:

- A arquitetura está decidida e é **conferida por scripts**, não só descrita.
- Erros são valores: os usecases retornam um `Result<T>` selado e nunca lançam exceção.
- Um único gerenciador de estado, o Bloc, para tudo.
- Um design system claro/escuro completo, com mais de 70 widgets base, todos
  feitos a partir de tokens.
- Telas de exemplo rodando sobre **repositórios falsos e locais**: o app
  funciona num clone novo, sem backend e sem conta.
- Regras, skills e hooks para ferramentas de IA em `.claude/`, além do
  `CLAUDE.md` e do `AGENTS.md`.

Os textos da interface estão em português do Brasil (`pt-BR`); código,
comentários e documentação para agentes estão em inglês.

#### Como funciona

**Inicialização.** O `lib/main.dart` faz quatro coisas, nesta ordem:

1. Lê a configuração com `EnvConfig.fromEnvironment()` (valores de `--dart-define`).
2. Registra todas as dependências com `setupDependencies(config)` (`lib/core/di/injection_container.dart`).
3. Inicia os dois Blocs globais: `ThemeModeBloc` (carrega o tema salvo) e `SessionBloc` (confere a sessão salva).
4. Monta o roteador e roda o app dentro de `Monitoring.run`, que liga o Sentry só quando há um DSN.

**Camadas.** O código é organizado por feature, e toda feature tem as mesmas quatro camadas:

```
lib/features/<feature>/
  domain/         entidades, interfaces de repositório, usecases (Dart puro)
  data/           implementações dos repositórios, modelos com fromJson/toJson escritos à mão
  application/    Blocs que chamam usecases
  presentation/   páginas, widgets e <feature>_strings.dart
  <feature>_feature.dart   void register<Feature>Feature(GetIt sl)
```

```mermaid
flowchart LR
  P[presentation] --> A[application]
  P --> D[domain]
  A --> D
  DA[data] --> D
  D --> C[core puro: error, usecase, utils, logger, porta de sessão]
  DI[core/di] -.registra.-> DA
  DI -.registra.-> A
```

| Regra | Por quê |
| --- | --- |
| `domain` importa só o SDK do Dart, `equatable` e arquivos Dart puros de `core/` | As regras de negócio continuam testáveis sem Flutter nem plugins |
| `data` implementa as interfaces de `domain` | Um repositório falso é trocado por um real só na DI |
| `presentation` nunca importa `data` | As telas não sabem de onde vêm os dados |
| Uma feature nunca importa outra feature, nem `lib/app` | Dá para apagar ou mover uma feature sem quebrar as outras |
| `core/` nunca importa uma feature, exceto `core/di` | `core/di` é a raiz de composição, o único lugar que liga tudo |

Quando o `core` precisa de algo de uma feature, ele declara uma **porta**.
Exemplo: o `SessionBloc` (em `core/session`) precisa ler e encerrar a sessão,
então depende da interface `SessionPort`. A feature de auth implementa essa
interface no `AuthSessionAdapter`, e o `core/di` liga os dois.

**Result e erros.** Os erros viajam em duas formas, cada uma num sentido:

```mermaid
flowchart LR
  R[ApiClient / storage] -- lança AppException --> Repo[Repositório]
  Repo -- lança --> U[Usecase]
  U -- mapExceptionToFailure --> RES["Result&lt;T&gt;: Success ou ResultFailure(Failure)"]
  RES --> B[Bloc: switch no Result, emite estado]
```

- A infraestrutura **lança** subtipos de `AppException`: `NetworkException`,
  `ServerException(statusCode)`, `UnauthorizedException`, `StorageException`.
- O usecase valida a entrada, chama o repositório dentro de `try/catch` e
  **retorna** `Result<T>`. Ele nunca lança exceção.
- O `mapExceptionToFailure` (`core/error/failure_mapper.dart`) transforma a
  exceção num `Failure`. Qualquer coisa desconhecida vira `UnexpectedFailure`.
- `Result` e `Failure` são `sealed`, então um `switch` sobre eles precisa
  tratar todos os casos, e o compilador rejeita um ramo faltando. O `Result`
  também tem `fold` e `map`.
- Cada `Failure` traz uma mensagem em pt-BR que a tela pode mostrar direto.

| Exceção | Failure | Mensagem padrão |
| --- | --- | --- |
| `NetworkException` | `NetworkFailure` | Sem conexão. Tente de novo em instantes. |
| `UnauthorizedException` | `UnauthorizedFailure` | Sua sessão expirou. Entre novamente. |
| `ServerException` | `ServerFailure(statusCode)` | Não foi possível concluir. Tente de novo. |
| `StorageException` | `StorageFailure` | Não foi possível acessar os dados do aparelho. |
| qualquer outra | `UnexpectedFailure` | Algo deu errado. Tente de novo. |
| (validação no usecase) | `ValidationFailure` | definida pelo usecase |

Todo usecase implementa `UseCase<T, Params>` (`core/usecase/usecase.dart`) e é
chamado como uma função: `await signIn(params)`. Um usecase sem entrada
recebe `const NoParams()`.

**Injeção de dependências.** O [GetIt](https://pub.dev/packages/get_it) é o
service locator, exposto como `sl`. O `setupDependencies` registra primeiro os
serviços do core (config, logger, secure storage, preferências, `http.Client`,
`ApiClient`, `ThemeModeBloc`), depois chama `registerAuthFeature` e
`registerExamplesFeature`, e só então registra o `SessionBloc`, porque ele
precisa da `SessionPort` que a feature de auth fornece. Repositórios e
usecases são lazy singletons; os Blocs de página são factories (um novo por
tela). Só a raiz de composição (`core/di`, `lib/app`, `main.dart`) lê o `sl`;
os widgets recebem os Blocs pelo `BlocProvider`.

**Rotas.** [go_router](https://pub.dev/packages/go_router). Cada caminho é
uma constante em `lib/app/navigation/app_routes.dart`; as rotas ficam em
`app_router.dart`. O roteador escuta o `SessionBloc` e refaz o redirect a cada
mudança de sessão. A política de acesso é uma função pura, `resolveRedirect`,
por isso tem teste unitário:

| Status da sessão | Regra |
| --- | --- |
| `unknown` | Fica na splash (`/`); qualquer outro caminho vai para a splash |
| `unauthenticated` | Caminhos públicos (`/entrar`, `/criar-conta`) são permitidos; o resto vai para `/entrar` |
| `authenticated` | Caminhos públicos e a splash vão para `/inicio`; o resto é permitido |

A área logada é um `StatefulShellRoute.indexedStack` com duas abas, Início
(`/inicio`) e Configurações (`/configuracoes`), então cada aba guarda a própria
pilha. O Bloc da página é criado na rota com `BlocProvider`, e a navegação
chega à página como callbacks, então as páginas nunca importam o roteador.

**Fluxo da sessão.**

```mermaid
stateDiagram-v2
  [*] --> unknown: o app abre (splash)
  unknown --> authenticated: SessionChecked acha um usuário salvo
  unknown --> unauthenticated: nenhum usuário salvo
  unauthenticated --> authenticated: SessionStarted (entrar / criar conta)
  authenticated --> unauthenticated: SessionEnded (sair)
```

Sair sempre encerra a sessão localmente, mesmo que a porta falhe ao limpar o
armazenamento.

**Convenções de Bloc.** O Bloc é o único gerenciador de estado: sem Cubit, sem
`provider`, sem `ChangeNotifier`. Eventos entram, estados saem, e os dois são
`Equatable`.

| | Bloc de feature | Bloc local da tela |
| --- | --- | --- |
| Guarda | Dados e fluxos feitos a partir de usecases | Estado passageiro de uma tela (aba, chip selecionado) |
| Chama usecases | Sim | Nunca |
| Exemplo | `SignInBloc`, `ActivityListBloc` | `DemoSelectionBloc` |

Um handler típico: emite um estado de carregamento, chama o usecase, faz um
`switch` no `Result` e emite sucesso ou falha (veja o `SignInBloc`). Ele ignora
um novo envio enquanto um está carregando. O `emit` só é chamado dentro de um
handler; um timer ou callback de stream adiciona um evento.

**Design system.** As cores ficam em `lib/core/theme/app_colors.dart`, em
`AppColors.light` e `AppColors.dark`, com os mesmos nomes de papel nos dois
modos; o modo escuro muda só as cores e não tem sombras. Espaçamento, raio,
tamanhos e durações são tokens em `app_tokens.dart`, e os estilos de texto
ficam em `app_typography.dart` (Inter 400/500/700). As medidas acompanham a
tela pelo `flutter_screenutil_plus`, sobre um quadro de design de 360 x 690
(`AppScreen.designSize`). A escala acontece só dentro dos tokens, então um
widget escreve `AppSpacing.lg`, nunca `16.w`. Os tokens são getters, por isso
não são `const`.

```dart
final c = context.colors;                       // paleta do modo ativo
Text('Olá', style: AppTypography.title.copyWith(color: c.textPrimary));
SizedBox(height: AppSpacing.lg);                // escala: xxs 2, xs 4 ... x4l 40
BorderRadius r = AppRadius.brMd;                // xs 6 ... xl 22, full
```

Os widgets nunca têm textos, cores, medidas ou caminhos de asset literais: os
textos vão para `*_strings.dart`, cores e medidas vêm dos tokens, e os
caminhos de asset de `core/constants/assets/`. O modo do tema segue o sistema
por padrão; dá para forçá-lo em Configurações, e a escolha fica salva no
`shared_preferences`.

**Configuração.** Não há flavors: um único `lib/main.dart`. Dois valores
opcionais vêm por `--dart-define`, ambos com padrão seguro:

| Chave | Padrão | Uso |
| --- | --- | --- |
| `API_BASE_URL` | `https://api.example.com` | URL base do `ApiClient` |
| `SENTRY_DSN` | vazio | Vazio desliga o Sentry |

Os scripts `scripts/run.sh` e `scripts/build.sh` passam
`--dart-define-from-file=.env.json` automaticamente quando o `.env.json`
existe. Esse arquivo está no gitignore; copie-o de `.env.example.json`.

**Rede e armazenamento.** O `ApiClient` (`core/network/api_client.dart`) é um
cliente JSON fino sobre o `package:http`. Ele resolve os caminhos a partir de
`API_BASE_URL`, envia o token salvo como `Authorization: Bearer`, tem timeout
de 30 segundos e converte falhas em exceções: 401 vira `UnauthorizedException`,
qualquer outro status fora de 2xx vira `ServerException`, e timeout ou erros de
socket e de cliente viram `NetworkException`. O `SecureStorage` envolve o
`flutter_secure_storage` (token e usuário); o `PreferencesStorage` envolve o
`shared_preferences` (tema). Todas as chaves ficam em `StorageKeys`.

**Autenticação falsa.** O `FakeAuthRepository` faz o papel de backend. Ele
espera 600 ms para simular a rede, aceita qualquer e-mail válido com senha de
pelo menos 8 caracteres e salva um token falso e o usuário no secure storage.
Ao entrar, o nome é tirado do e-mail (`maria.silva@x.com` vira `Maria Silva`).

**Ferramentas.** Verificações mecânicas mantêm as regras de pé:

| Ferramenta | O que confere |
| --- | --- |
| `scripts/analyze.sh` | `dart format` (falha com arquivo não formatado) e `flutter analyze` |
| `scripts/test.sh` | Roda o `flutter test` e imprime um resumo por feature, as falhas e os 10 testes mais lentos (`tool/test_summary.dart`) |
| `check_layers.py` | Fronteiras entre camadas: pureza do domain (também via imports do `core`), presentation importando data, data ou application importando presentation, imports entre features, core importando features |
| `audit_rules.py` | O que o analyzer não pega: Cubit, provider/ChangeNotifier, geração de código de JSON, textos literais, literais de cor, espaçamento e raio, campos decimais guardados como `double` |
| `tool/validate_skills.py` | As skills de `.claude/skills/` seguem o formato de skill |
| `.githooks/commit-msg` | Toda mensagem de commit segue `tipo(escopo): mensagem` com um tipo permitido e não tem trailer de atribuição |

O `check_layers.py` e o `audit_rules.py` ficam em
`.claude/skills/check-layers/scripts/` e
`.claude/skills/audit-golden-rules/scripts/`. Eles usam só a biblioteca
padrão do Python, e as exceções ficam em `.claude/skill-config/`, cada uma
com um motivo escrito. Hoje a única exceção permitida é o `core/di` importar
features.

**Começando um app novo a partir do template.**

1. No GitHub, clique em **Use this template** e clone o novo repositório.
2. Rode `flutter pub get`.
3. Renomeie o app. O template usa o package Dart `flutter_app_template`, o
   application id e bundle id `com.example.app_template` e o nome exibido
   `App Template`. O jeito mais rápido é o script da skill
   `new-app-bootstrap`, que também cobre o que os comandos abaixo esquecem
   (`CFBundleName`, `MainActivity.kt` e os mocks de `PackageInfo` nos testes):

   ```bash
   python3 .claude/skills/new-app-bootstrap/scripts/bootstrap.py rename --name "Seu App" --app-id com.suaempresa.seuapp --apply
   python3 .claude/skills/new-app-bootstrap/scripts/bootstrap.py check   # o que ainda sobrou do template
   ```

   À mão:

   ```bash
   # Application id (Android) e bundle id (iOS) (change_app_package_name é dev dependency)
   dart run change_app_package_name:main com.suaempresa.seuapp

   # Nome exibido no aparelho
   dart pub global activate rename
   rename setAppName --targets android,ios --value "Seu App"

   # Nome do package Dart: troque `name:` no pubspec.yaml e substitua os imports
   grep -rl 'package:flutter_app_template/' lib test | xargs sed -i '' 's|package:flutter_app_template/|package:seu_app/|g'
   ```

   No Linux, use `sed -i` (sem as aspas vazias). Depois troque o `App.title`
   em `lib/app/app.dart` e a `description` no `pubspec.yaml`.
4. Ative o hook de commit: `git config core.hooksPath .githooks`.
5. Troque a marca: substitua os valores de `AppColors.light` e `AppColors.dark`.
6. Remova as telas de exemplo (abaixo) e escreva as features do app.
7. Ligue um backend: implemente o `AuthRepository` com o `ApiClient` e
   registre-o em `registerAuthFeature` no lugar do `FakeAuthRepository`. Nada
   mais precisa mudar.

**Removendo as telas de exemplo.** Todas as demonstrações ficam em `lib/features/examples`:

1. Apague `lib/features/examples` e `test/features/examples`.
2. Tire `registerExamplesFeature` de `lib/core/di/injection_container.dart`.
3. Em `lib/app/navigation/`, remova as rotas de exemplo (`_exampleRoutes`,
   `_openDemo`, `transferDone`) e os caminhos de exemplo em `app_routes.dart`.
4. Troque o conteúdo de `HomePage` e apague `home_demo.dart`.

**Criando uma feature.** A skill `new-feature-scaffold` gera a fatia inteira
(entidade, repositório, usecase, model, repositório fake, Bloc, página,
strings e testes em todas as camadas), registra no DI e adiciona o caminho
em `AppRoutes`:

```bash
python3 .claude/skills/new-feature-scaffold/scripts/scaffold.py --feature pets --entity Pet \
  --title "Meus pets" --path /inicio/pets --field name:String --field species:String --apply
```

Ela imprime o `GoRoute` para adicionar em `app_router.dart`. À mão:

1. Crie `lib/features/<feature>/{domain,data,application,presentation}`.
2. Registre as dependências em `<feature>_feature.dart` e chame essa função
   em `setupDependencies`.
3. Adicione o caminho em `app_routes.dart` e um `GoRoute` em `app_router.dart`,
   criando o Bloc da página com `BlocProvider`. Caminhos públicos vão em `AppRoutes.public`.
4. Espelhe os testes em `test/`.

#### Funcionalidades Implementadas

| Seção | O que faz |
| --- | --- |
| **Splash** | Aparece enquanto a sessão salva é conferida |
| **Entrar / Criar conta** | Formulários com validação, rodando sobre o repositório falso |
| **Início** | Shell com navegação inferior e uma grade de 17 demonstrações |
| **Telas de exemplo** | 6 telas: painel, extrato, detalhe, formulário (transferência), sucesso e estados (carregando, vazio, erro, offline) |
| **Catálogos de componentes** | 11 páginas: widgets, barra inferior, modais, bottom sheets, toasts, gráficos, controles, formulários, navegação, conversa e mídia, cartões |
| **Configurações** | Menu da conta, modo do tema (sistema, claro, escuro), versão do app e saída |
| **Core** | Config, DI, `Result`, erros tipados, logger, Sentry opcional, cliente HTTP, secure storage e preferências, sessão, tokens do tema, validadores e formatadores |

#### Estrutura do projeto

```
lib/
  main.dart          bootstrap: config, DI, Sentry opcional, rotas, runApp
  app/               App (temas, pt-BR, blocs globais) e navigation/
  core/
    config/          EnvConfig (via --dart-define)
    constants/       assets/ (caminhos), strings/ (textos comuns), keys/ (storage)
    di/              injection_container.dart (raiz de composição)
    error/           AppException, Failure, Result, failure_mapper
    logging/         AppLogger (interface pura) e DebugAppLogger
    monitoring/      Sentry, ligado só se SENTRY_DSN estiver definido
    network/         ApiClient (http + token + erros tipados)
    session/         SessionBloc e SessionPort
    storage/         SecureStorage e PreferencesStorage
    theme/           tokens, paletas claro/escuro, ThemeData, modo do tema
    usecase/         contrato UseCase
    utils/           validators, formatters, initials, search
    widgets/         componentes do design system, dialogs/ e snackbar
  features/
    auth/            splash, entrar, criar conta (FakeAuthRepository)
    examples/        telas de demonstração com dados falsos (descartável)
    home/            shell com navegação inferior e a grade de demonstrações
    settings/        aba de configurações
assets/              images/ vectors/ audios/ fonts/ (Inter, OFL)
scripts/             run.sh build.sh test.sh analyze.sh
tool/                resumo de testes e validação das skills
.claude/             skills, rules, hooks e permissões para agentes de IA
.githooks/           commit-msg
docs/                design-system-backlog.md
```

Os assets são organizados por tipo. Cada arquivo tem o nome da sua constante
Dart em snake_case (`AppImages.appLogo` é `assets/images/app_logo.png`).

#### Configuração para agentes de IA

A pasta `.claude/` guarda as regras para agentes de IA. O `CLAUDE.md` traz as
regras de ouro e o `AGENTS.md` é uma versão curta para outras ferramentas.

| Skill | Quando usar |
| --- | --- |
| `flutter-clean-architecture` | Criar ou mover uma feature, ligar a DI |
| `flutter-bloc-state` | Escrever um Bloc, evento ou estado |
| `flutter-concurrency` | Debounce, resposta atrasada, envio duplo, polling e isolates |
| `flutter-lifecycle` | Visibilidade da tela, segundo plano, processo encerrado, permissões, botão voltar |
| `dart-result-and-models` | Usecases, repositórios, modelos e JSON |
| `dart-null-safety` | Quando usar `?`, `!`, `late` e `??`, e quando não usar nenhum |
| `flutter-ui-constants` | Telas e widgets (textos, cores, espaçamentos, assets) |
| `flutter-accessibility` | Leitor de tela, áreas de toque, texto a 200% e contraste, com os testes |
| `flutter-testing-conventions` | Escrever ou corrigir testes |
| `flutter-dart-style` | Revisão de código: nomes, erros e logs, switch, higiene de widgets |
| `flutter-offline-first` | Persistência local e sync (adicione sembast/sqflite antes) |
| `flutter-packages` | Adicionar, trocar, remover ou atualizar um pacote |
| `git-commit-conventions` | Commits (Conventional, em português, sem trailer de IA) |
| `check-layers` | Conferir as fronteiras entre camadas |
| `audit-golden-rules` | Conferir as regras que o analyzer não pega |

O `.claude/settings.json` bloqueia push, criação de branch, merge, rebase e
execução em emulador ou aparelho, e pede confirmação antes de comandos git
destrutivos, `flutter clean`, `dart fix` e mudanças de dependência. Dois hooks
em `.claude/hooks/` bloqueiam commits com trailer de atribuição e pull
requests para qualquer base que não seja `homolog`.

#### Principais Conquistas

- [x] Clean Architecture por feature, com as camadas conferidas por scripts
- [x] `Result<T>` selado e falhas tipadas; usecases nunca lançam exceção
- [x] Rotas que respeitam a sessão, com política de redirect pura e testada
- [x] Design system claro e escuro com todos os itens do backlog concluídos
- [x] 91 arquivos de teste cobrindo core, features, navegação, widgets nos dois temas e as ferramentas
- [x] Hook de mensagem de commit e proteções para agentes de IA
- [ ] Integração contínua (ainda não há workflow do GitHub Actions)
- [ ] Traduções além do pt-BR (o app suporta um único idioma)

## Tecnologias

O projeto foi desenvolvido com as seguintes tecnologias e ferramentas:

### Mobile

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [material_ui](https://pub.dev/packages/material_ui)
- [flutter_screenutil_plus](https://pub.dev/packages/flutter_screenutil_plus)
- [flutter_svg](https://pub.dev/packages/flutter_svg), [cached_network_image](https://pub.dev/packages/cached_network_image), [google_fonts](https://pub.dev/packages/google_fonts), [intl](https://pub.dev/packages/intl)
- [connectivity_plus](https://pub.dev/packages/connectivity_plus), [device_info_plus](https://pub.dev/packages/device_info_plus), [package_info_plus](https://pub.dev/packages/package_info_plus), [permission_handler](https://pub.dev/packages/permission_handler), [url_launcher](https://pub.dev/packages/url_launcher)

### Arquitetura

Clean Architecture por feature: domain em Dart puro, Blocs na camada de
application, Flutter só em presentation e um `core/` compartilhado.

- [Bloc](https://bloclibrary.dev/)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Rede e persistência

- [http](https://pub.dev/packages/http)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- [shared_preferences](https://pub.dev/packages/shared_preferences)

### Observabilidade

- [logger](https://pub.dev/packages/logger)
- [sentry_flutter](https://pub.dev/packages/sentry_flutter)

### Testes

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)
- [fake_async](https://pub.dev/packages/fake_async)

### Ferramentas

- [flutter_lints](https://pub.dev/packages/flutter_lints)
- [change_app_package_name](https://pub.dev/packages/change_app_package_name)
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)
- [Python 3](https://www.python.org/) (verificação de camadas e regras, hook de commit)

## Como Contribuir

Se você quiser contribuir com o projeto, siga estes passos:

#### Passo 1

Faça um fork deste repositório e clone-o na sua máquina com o código abaixo.

```bash
git clone https://github.com/Anderson-Andre-P/flutter_app_template.git
```

#### Passo 2

Crie uma branch nova com um nome que descreva a sua contribuição.

```bash
git checkout -b minha-feature
```

#### Passo 3

Implemente suas mudanças ou adições. As regras do código estão no
[CLAUDE.md](CLAUDE.md); o trabalho do design system, no
[design-system-backlog.md](docs/design-system-backlog.md).

#### Passo 4

Rode as verificações necessárias para garantir que as mudanças funcionam.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
```

#### Passo 5

Faça o commit das mudanças e envie para o seu repositório. As mensagens são
em português, no formato `tipo(escopo): mensagem`, com um dos tipos `feat`,
`fix`, `chore`, `docs`, `refactor`, `perf`, `test` ou `build`, e sem linha de
coautoria.

```bash
git config core.hooksPath .githooks
git commit -m "feat(auth): adiciona recuperação de senha"
```

#### Passo 6

Abra um pull request para este repositório, descrevendo as mudanças e dando informações adicionais se precisar.

Depois que o pull request for aceito, você pode apagar a sua branch.

## Executando o Projeto

Antes de rodar, você precisa ter instalados o [Git](https://git-scm.com), o
[Flutter](https://flutter.dev/) 3.47 ou mais novo (stable, com Dart 3.13, como
pede o `pubspec.yaml`) e o Python 3.9+ para as verificações e o hook de commit.
Para iOS também é preciso o [Xcode](https://developer.apple.com/xcode/) (iOS 13.0
ou mais novo); no Android vale o SDK mínimo padrão do Flutter.

```bash
# Clonando o repositório
$ git clone https://github.com/Anderson-Andre-P/flutter_app_template.git

# Entrando na pasta do projeto
$ cd flutter_app_template

# Instalando as dependências
$ flutter pub get

# Configuração opcional (API_BASE_URL, SENTRY_DSN)
$ cp .env.example.json .env.json

# Rodando o projeto (argumentos extras vão para o flutter run, ex.: -d <aparelho>)
$ bash scripts/run.sh

# Verificando e testando
$ bash scripts/analyze.sh
$ bash scripts/test.sh
```

Qualquer e-mail com senha de 8 caracteres ou mais entra, porque a
autenticação é falsa.

### Gerando builds

O `scripts/build.sh` gera um artefato de release e lê o `.env.json` quando ele
existe. Argumentos extras vão direto para o `flutter build`.

```bash
$ bash scripts/build.sh apk
$ bash scripts/build.sh appbundle
$ bash scripts/build.sh ipa
```

Sem o script, passe a configuração você mesmo:

```bash
$ flutter run --dart-define-from-file=.env.json
$ flutter run --dart-define=API_BASE_URL=https://api.seuapp.com
```

## Contato

Se tiver dúvidas ou sugestões sobre o projeto, abra uma
[issue](https://github.com/Anderson-Andre-P/flutter_app_template/issues) ou entre em contato. Obrigado pelo
interesse e pelo apoio ao projeto!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## Licença

Este projeto está sob a licença MIT. Leia o arquivo [LICENSE](LICENSE.md) para
mais detalhes. A fonte Inter está sob a
[SIL Open Font License](assets/fonts/OFL.txt).

<a href="#top">Voltar ao topo</a>

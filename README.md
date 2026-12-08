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
  <a href="#about">About</a> &#xa0; | &#xa0;
  <a href="#technologies">Technologies</a> &#xa0; | &#xa0;
  <a href="#how-to-contribute">How to Contribute</a> &#xa0; | &#xa0;
  <a href="#executing-project">Executing Project</a> &#xa0; | &#xa0;
  <a href="#license">License</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Author</a>
</p>

<p align="center"><b>English</b> &#xa0; | &#xa0; <a href="README-pt-BR.md">Português (Brasil)</a></p>

## About

Every new Flutter app starts with the same week of work: folders, dependency
injection, routing, error handling, storage, an HTTP client, a theme, base
widgets, tests and lint rules. Done again for each app, it is also done a
little differently each time. This template removes that week. It is the
starting point of the owner's Flutter apps (Android and iOS): a new app is
created from it and only writes its own screens.

What makes it different from a plain `flutter create`:

- The architecture is decided and **checked by scripts**, not only described.
- Errors are values: usecases return a sealed `Result<T>` and never throw.
- One state manager, Bloc, for everything.
- A complete light/dark design system with more than 70 base widgets, all
  built from tokens.
- Example screens running on **fake, local repositories**: the app works on
  a fresh clone, with no backend and no account.
- Agent rules, skills and hooks for AI coding tools in `.claude/`, plus
  `CLAUDE.md` and `AGENTS.md`.

The user interface copy is in Brazilian Portuguese (`pt-BR`); code, comments
and agent docs are in English.

#### How it works

**Start-up.** `lib/main.dart` does four things, in this order:

1. Reads the configuration with `EnvConfig.fromEnvironment()` (values from `--dart-define`).
2. Registers every dependency with `setupDependencies(config)` (`lib/core/di/injection_container.dart`).
3. Starts the two app-wide Blocs: `ThemeModeBloc` (loads the saved theme) and `SessionBloc` (checks the stored session).
4. Builds the router and runs the app inside `Monitoring.run`, which enables Sentry only when a DSN is set.

**Layers.** Code is organised by feature, and each feature has the same four layers:

```
lib/features/<feature>/
  domain/         entities, repository interfaces, usecases (pure Dart)
  data/           repository implementations, models with hand-written fromJson/toJson
  application/    Blocs that call usecases
  presentation/   pages, widgets and <feature>_strings.dart
  <feature>_feature.dart   void register<Feature>Feature(GetIt sl)
```

```mermaid
flowchart LR
  P[presentation] --> A[application]
  P --> D[domain]
  A --> D
  DA[data] --> D
  D --> C[pure core: error, usecase, utils, logger, session port]
  DI[core/di] -.registers.-> DA
  DI -.registers.-> A
```

| Rule | Why |
| --- | --- |
| `domain` imports only the Dart SDK, `equatable` and pure-Dart `core/` files | Business rules stay testable without Flutter or plugins |
| `data` implements the `domain` interfaces | A fake repository can be swapped for a real one in DI only |
| `presentation` never imports `data` | Screens do not know where data comes from |
| A feature never imports another feature, nor `lib/app` | Features can be deleted or moved without breaking others |
| `core/` never imports a feature, except `core/di` | `core/di` is the composition root, the only place that wires everything |

When `core` needs something from a feature, it declares a **port**. Example:
`SessionBloc` (in `core/session`) needs to read and end the session, so it
depends on the `SessionPort` interface. The auth feature implements it in
`AuthSessionAdapter`, and `core/di` connects both.

**Result and errors.** Errors travel in two forms, each in one direction:

```mermaid
flowchart LR
  R[ApiClient / storage] -- throws AppException --> Repo[Repository]
  Repo -- throws --> U[Usecase]
  U -- mapExceptionToFailure --> RES["Result&lt;T&gt;: Success or ResultFailure(Failure)"]
  RES --> B[Bloc: switch on Result, emits state]
```

- Infrastructure **throws** `AppException` subtypes: `NetworkException`,
  `ServerException(statusCode)`, `UnauthorizedException`, `StorageException`.
- A usecase validates its input, calls the repository inside `try/catch` and
  **returns** `Result<T>`. It never throws.
- `mapExceptionToFailure` (`core/error/failure_mapper.dart`) turns the
  exception into a `Failure`. Anything unknown becomes `UnexpectedFailure`.
- `Result` and `Failure` are `sealed`, so a `switch` over them must handle
  every case, and the compiler rejects a missing branch. `Result` also has
  `fold` and `map`.
- Each `Failure` carries a user-facing message in pt-BR that a screen can
  show directly.

| Exception | Failure | Default message |
| --- | --- | --- |
| `NetworkException` | `NetworkFailure` | Sem conexão. Tente de novo em instantes. |
| `UnauthorizedException` | `UnauthorizedFailure` | Sua sessão expirou. Entre novamente. |
| `ServerException` | `ServerFailure(statusCode)` | Não foi possível concluir. Tente de novo. |
| `StorageException` | `StorageFailure` | Não foi possível acessar os dados do aparelho. |
| anything else | `UnexpectedFailure` | Algo deu errado. Tente de novo. |
| (input check in the usecase) | `ValidationFailure` | set by the usecase |

Every usecase implements `UseCase<T, Params>` (`core/usecase/usecase.dart`)
and is called like a function: `await signIn(params)`. A usecase with no
input receives `const NoParams()`.

**Dependency injection.** [GetIt](https://pub.dev/packages/get_it) is the
service locator, exposed as `sl`. `setupDependencies` first registers the
core services (config, logger, secure storage, preferences, `http.Client`,
`ApiClient`, `ThemeModeBloc`), then calls `registerAuthFeature` and
`registerExamplesFeature`, and only then registers `SessionBloc`, because it
needs the `SessionPort` the auth feature provides. Repositories and usecases
are lazy singletons; page Blocs are factories (a new one per screen). Only
the composition root (`core/di`, `lib/app`, `main.dart`) reads `sl`; widgets
get Blocs through `BlocProvider`.

**Routing.** [go_router](https://pub.dev/packages/go_router). Every path is a
constant in `lib/app/navigation/app_routes.dart`; the routes are in
`app_router.dart`. The router listens to `SessionBloc` and re-runs the
redirect on every session change. The access policy is a pure function,
`resolveRedirect`, so it is unit-tested:

| Session status | Rule |
| --- | --- |
| `unknown` | Stay on the splash (`/`); any other path goes to the splash |
| `unauthenticated` | Public paths (`/entrar`, `/criar-conta`) are allowed; anything else goes to `/entrar` |
| `authenticated` | Public paths and the splash go to `/inicio`; the rest is allowed |

The signed-in area is a `StatefulShellRoute.indexedStack` with two tabs, Início
(`/inicio`) and Configurações (`/configuracoes`), so each tab keeps its own
stack. The page Bloc is created in the route with `BlocProvider`, and
navigation is passed to the page as callbacks, so pages never import the
router.

**Session flow.**

```mermaid
stateDiagram-v2
  [*] --> unknown: app starts (splash)
  unknown --> authenticated: SessionChecked finds a stored user
  unknown --> unauthenticated: no stored user
  unauthenticated --> authenticated: SessionStarted (sign in / sign up)
  authenticated --> unauthenticated: SessionEnded (sign out)
```

Signing out always ends the session locally, even if the port fails to clean
up storage.

**Bloc conventions.** Bloc is the only state manager: no Cubit, no `provider`,
no `ChangeNotifier`. Events go in, states come out, and both are `Equatable`.

| | Feature-level Bloc | Screen-local Bloc |
| --- | --- | --- |
| Holds | Data and flows built from usecases | Transient UI state of one screen (selected tab, chip) |
| Calls usecases | Yes | Never |
| Example | `SignInBloc`, `ActivityListBloc` | `DemoSelectionBloc` |

A typical handler: emit a loading state, call the usecase, then `switch` on
the `Result` and emit success or failure (see `SignInBloc`). It ignores a new
submit while one is loading. `emit` is only called inside a handler; a timer
or stream callback adds an event instead.

**Design system.** Colours live in `lib/core/theme/app_colors.dart`, in
`AppColors.light` and `AppColors.dark`, with the same role names in both
modes; dark mode differs only in colours and has no shadows. Spacing, radius,
sizes and durations are tokens in `app_tokens.dart`, and text styles are in
`app_typography.dart` (Inter 400/500/700). Sizes follow the screen through
`flutter_screenutil_plus`, on a 360 x 690 design frame (`AppScreen.designSize`).
The scaling happens only inside the tokens, so a widget writes `AppSpacing.lg`,
never `16.w`. Tokens are getters, so they are not `const`.

```dart
final c = context.colors;                       // palette of the active mode
Text('Olá', style: AppTypography.title.copyWith(color: c.textPrimary));
SizedBox(height: AppSpacing.lg);                // scale: xxs 2, xs 4 ... x4l 40
BorderRadius r = AppRadius.brMd;                // xs 6 ... xl 22, full
```

Widgets never contain literal strings, colours, sizes or asset paths:
strings go to `*_strings.dart`, colours and sizes come from the tokens, and
asset paths from `core/constants/assets/`. The theme mode follows the system
by default; it can be forced in Settings and is saved in `shared_preferences`.

**Configuration.** There are no flavors: one `lib/main.dart`. Two optional
values come from `--dart-define`, both with safe defaults:

| Key | Default | Use |
| --- | --- | --- |
| `API_BASE_URL` | `https://api.example.com` | Base URL of `ApiClient` |
| `SENTRY_DSN` | empty | Empty disables Sentry |

`scripts/run.sh` and `scripts/build.sh` pass `--dart-define-from-file=.env.json`
automatically when `.env.json` exists. That file is git-ignored; copy it from
`.env.example.json`.

**Networking and storage.** `ApiClient` (`core/network/api_client.dart`) is a
thin JSON client over `package:http`. It resolves paths against
`API_BASE_URL`, attaches the stored token as `Authorization: Bearer`, times out
after 30 seconds, and converts failures into exceptions: 401 to
`UnauthorizedException`, any other non-2xx to `ServerException`, timeouts and
socket or client errors to `NetworkException`. `SecureStorage` wraps
`flutter_secure_storage` (token and user); `PreferencesStorage` wraps
`shared_preferences` (theme). Every key is in `StorageKeys`.

**Fake authentication.** `FakeAuthRepository` stands in for a backend. It
waits 600 ms to simulate the network, accepts any valid e-mail with a password
of at least 8 characters, and saves a fake token and the user in secure
storage. On sign in, the name is derived from the e-mail
(`maria.silva@x.com` becomes `Maria Silva`).

**Tooling.** Mechanical checks keep the rules honest:

| Tool | What it checks |
| --- | --- |
| `scripts/analyze.sh` | `dart format` (fails on unformatted files) and `flutter analyze` |
| `scripts/test.sh` | Runs `flutter test` and prints a summary per feature, the failures and the 10 slowest tests (`tool/test_summary.dart`) |
| `check_layers.py` | Layer boundaries: domain purity (also through `core` imports), presentation importing data, data or application importing presentation, cross-feature imports, core importing features |
| `audit_rules.py` | What the analyzer does not catch: Cubit, provider/ChangeNotifier, JSON code generation, literal user strings, colour, spacing and radius literals, decimal fields stored as `double` |
| `tool/validate_skills.py` | The agent skills in `.claude/skills/` follow the skill format |
| `.githooks/commit-msg` | Every commit message is `tipo(escopo): mensagem` with an allowed type, and has no attribution trailer |

`check_layers.py` and `audit_rules.py` live in `.claude/skills/check-layers/scripts/`
and `.claude/skills/audit-golden-rules/scripts/`. They use only the Python
standard library, and their exceptions are in `.claude/skill-config/`, each
with a written reason. The only allowed exception today is `core/di`
importing features.

**Starting a new app from the template.**

1. On GitHub, click **Use this template** and clone the new repository.
2. Run `flutter pub get`.
3. Rename the app. The template uses the Dart package `flutter_app_template`,
   the application id and bundle id `com.example.app_template`, and the
   display name `App Template`. The quickest way is the script of the
   `new-app-bootstrap` skill, which also covers what the commands below miss
   (`CFBundleName`, `MainActivity.kt` and the `PackageInfo` mocks in tests):

   ```bash
   python3 .claude/skills/new-app-bootstrap/scripts/bootstrap.py rename --name "Your App" --app-id com.yourcompany.yourapp --apply
   python3 .claude/skills/new-app-bootstrap/scripts/bootstrap.py check   # what is left from the template
   ```

   By hand:

   ```bash
   # Android application id and iOS bundle id (change_app_package_name is a dev dependency)
   dart run change_app_package_name:main com.yourcompany.yourapp

   # Name shown on the device
   dart pub global activate rename
   rename setAppName --targets android,ios --value "Your App"

   # Dart package name: change `name:` in pubspec.yaml, then replace the imports
   grep -rl 'package:flutter_app_template/' lib test | xargs sed -i '' 's|package:flutter_app_template/|package:your_app/|g'
   ```

   On Linux, use `sed -i` (without the empty quotes). Then change `App.title`
   in `lib/app/app.dart` and `description` in `pubspec.yaml`.
4. Turn on the commit hook: `git config core.hooksPath .githooks`.
5. Change the brand: replace the values in `AppColors.light` and `AppColors.dark`.
6. Remove the example screens (below) and write the app's own features.
7. Connect a backend: implement `AuthRepository` with `ApiClient` and register
   it in `registerAuthFeature` instead of `FakeAuthRepository`. Nothing else
   needs to change.

**Removing the example screens.** All demos live in `lib/features/examples`:

1. Delete `lib/features/examples` and `test/features/examples`.
2. Remove `registerExamplesFeature` from `lib/core/di/injection_container.dart`.
3. In `lib/app/navigation/`, remove the example routes (`_exampleRoutes`,
   `_openDemo`, `transferDone`) and the example paths in `app_routes.dart`.
4. Replace the content of `HomePage` and delete `home_demo.dart`.

**Adding a feature.** The `new-feature-scaffold` skill generates the whole
slice (entity, repository, usecase, model, fake repository, Bloc, page,
strings and tests in every layer), registers it in DI and adds the path to
`AppRoutes`:

```bash
python3 .claude/skills/new-feature-scaffold/scripts/scaffold.py --feature pets --entity Pet \
  --title "Meus pets" --path /inicio/pets --field name:String --field species:String --apply
```

It prints the `GoRoute` to add to `app_router.dart`. By hand:

1. Create `lib/features/<feature>/{domain,data,application,presentation}`.
2. Register its dependencies in `<feature>_feature.dart` and call that function
   from `setupDependencies`.
3. Add the path to `app_routes.dart` and a `GoRoute` in `app_router.dart`,
   creating the page Bloc with `BlocProvider`. Public paths go in `AppRoutes.public`.
4. Mirror the tests under `test/`.

#### Functionalities Implemented

| Section | What it does |
| --- | --- |
| **Splash** | Shown while the stored session is checked |
| **Sign in / Sign up** | Forms with validation, running on the fake repository |
| **Home** | Shell with bottom navigation and a grid of 17 demos |
| **Example screens** | 6 screens: dashboard, statement, detail, form (transfer), success and states (loading, empty, error, offline) |
| **Component catalogues** | 11 pages: widgets, bottom bar, modals, bottom sheets, toasts, charts, controls, forms, navigation, chat and media, cards |
| **Settings** | Account menu, theme mode (system, light, dark), app version and sign out |
| **Core** | Config, DI, `Result`, typed errors, logger, optional Sentry, HTTP client, secure and preference storage, session, theme tokens, validators and formatters |

#### Project structure

```
lib/
  main.dart          bootstrap: config, DI, optional Sentry, router, runApp
  app/               App (themes, pt-BR, global blocs) and navigation/
  core/
    config/          EnvConfig (from --dart-define)
    constants/       assets/ (paths), strings/ (shared copy), keys/ (storage)
    di/              injection_container.dart (composition root)
    error/           AppException, Failure, Result, failure_mapper
    logging/         AppLogger (pure interface) and DebugAppLogger
    monitoring/      Sentry, on only when SENTRY_DSN is set
    network/         ApiClient (http + token + typed errors)
    session/         SessionBloc and SessionPort
    storage/         SecureStorage and PreferencesStorage
    theme/           tokens, light/dark palettes, ThemeData, theme mode
    usecase/         UseCase contract
    utils/           validators, formatters, initials, search
    widgets/         design system components, dialogs/ and snackbar
  features/
    auth/            splash, sign in, sign up (FakeAuthRepository)
    examples/        demo screens on fake data (disposable)
    home/            shell with bottom navigation and the demo grid
    settings/        settings tab
assets/              images/ vectors/ audios/ fonts/ (Inter, OFL)
scripts/             run.sh build.sh test.sh analyze.sh
tool/                test summary and skill validation
.claude/             skills, rules, hooks and permissions for AI agents
.githooks/           commit-msg
docs/                design-system-backlog.md
```

Assets are organised by type. Each file is named after its Dart constant in
snake_case (`AppImages.appLogo` is `assets/images/app_logo.png`).

#### AI agent setup

`.claude/` holds the rules for AI coding agents. `CLAUDE.md` has the golden
rules and `AGENTS.md` is a short version for other tools.

| Skill | When to use |
| --- | --- |
| `flutter-clean-architecture` | Creating or moving a feature, wiring DI |
| `flutter-bloc-state` | Writing a Bloc, event or state |
| `flutter-concurrency` | Debounce, stale replies, double submit, polling and isolates |
| `flutter-lifecycle` | Screen visibility, background/foreground, killed process, permissions, back button |
| `dart-result-and-models` | Usecases, repositories, models and JSON |
| `dart-null-safety` | When to use `?`, `!`, `late` and `??`, and when to use neither |
| `flutter-ui-constants` | Screens and widgets (strings, colours, spacing, assets) |
| `flutter-accessibility` | Screen reader, tap targets, 200% text and contrast, with their tests |
| `flutter-testing-conventions` | Writing or fixing tests |
| `flutter-dart-style` | Code review: naming, errors and logs, switch, widget hygiene |
| `flutter-offline-first` | Local persistence and sync (add sembast/sqflite first) |
| `flutter-packages` | Adding, swapping, removing or upgrading a package |
| `git-commit-conventions` | Commits (Conventional, in Portuguese, no AI trailer) |
| `check-layers` | Checking the boundaries between layers |
| `audit-golden-rules` | Checking the rules the analyzer does not catch |

`.claude/settings.json` denies pushes, branch creation, merges, rebases and
emulator or device runs, and asks before destructive git commands, `flutter
clean`, `dart fix` and dependency changes. Two hooks in `.claude/hooks/` block
commits with attribution trailers and pull requests into any base other than
`homolog`.

#### Main Achievements

- [x] Feature-first Clean Architecture, with the layers checked by scripts
- [x] Sealed `Result<T>` and typed failures; usecases never throw
- [x] Session-aware routing with a pure, unit-tested redirect policy
- [x] Light and dark design system with every item of the design-system backlog done
- [x] 91 test files covering core, features, navigation, widgets in both themes and the tooling
- [x] Commit message hook and AI agent guardrails
- [ ] Continuous integration (there is no GitHub Actions workflow yet)
- [ ] Translations beyond pt-BR (the app supports a single locale)

## Technologies

The project was developed using the following technologies and tools:

### Mobile

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [material_ui](https://pub.dev/packages/material_ui)
- [flutter_screenutil_plus](https://pub.dev/packages/flutter_screenutil_plus)
- [flutter_svg](https://pub.dev/packages/flutter_svg), [cached_network_image](https://pub.dev/packages/cached_network_image), [google_fonts](https://pub.dev/packages/google_fonts), [intl](https://pub.dev/packages/intl)
- [connectivity_plus](https://pub.dev/packages/connectivity_plus), [device_info_plus](https://pub.dev/packages/device_info_plus), [package_info_plus](https://pub.dev/packages/package_info_plus), [permission_handler](https://pub.dev/packages/permission_handler), [url_launcher](https://pub.dev/packages/url_launcher)

### Architecture

Feature-first Clean Architecture: a pure Dart domain, Blocs in the
application layer, Flutter only in presentation, and a shared `core/`.

- [Bloc](https://bloclibrary.dev/)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Network and persistence

- [http](https://pub.dev/packages/http)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- [shared_preferences](https://pub.dev/packages/shared_preferences)

### Observability

- [logger](https://pub.dev/packages/logger)
- [sentry_flutter](https://pub.dev/packages/sentry_flutter)

### Test

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)
- [fake_async](https://pub.dev/packages/fake_async)

### Tooling

- [flutter_lints](https://pub.dev/packages/flutter_lints)
- [change_app_package_name](https://pub.dev/packages/change_app_package_name)
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)
- [Python 3](https://www.python.org/) (layer and rule checks, commit hook)

## How to Contribute

If you want to contribute to the project, you can follow these steps:

#### Step 1

Fork this repository and clone it to your local machine using the code below.

```bash
git clone https://github.com/Anderson-Andre-P/flutter_app_template.git
```

#### Step 2

Create a new branch with a descriptive name for your contribution.

```bash
git checkout -b my-feature
```

#### Step 3

Implement your modifications or additions. The rules of the code are in
[CLAUDE.md](CLAUDE.md); the pending design-system work, in
[design-system-backlog.md](docs/design-system-backlog.md).

#### Step 4

Perform the necessary checks to ensure that your changes work properly.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
```

#### Step 5

Commit your changes and push them to your repository. Messages are in
Portuguese, in the format `tipo(escopo): mensagem`, with one of the types
`feat`, `fix`, `chore`, `docs`, `refactor`, `perf`, `test` or `build`, and no
co-author line.

```bash
git config core.hooksPath .githooks
git commit -m "feat(auth): adiciona recuperação de senha"
```

#### Step 6

Open a pull request against this repository, describing your changes and providing additional information if needed.

After your pull request is merged, you can delete your feature branch.

## Executing Project

Before running, you need [Git](https://git-scm.com),
[Flutter](https://flutter.dev/) 3.47 or later (stable, with Dart 3.13, as
required by `pubspec.yaml`) and Python 3.9+ for the checks and the commit hook.
Building for iOS also needs [Xcode](https://developer.apple.com/xcode/) (iOS 13.0
or later); Android uses Flutter's default minimum SDK.

```bash
# Cloning the repository
$ git clone https://github.com/Anderson-Andre-P/flutter_app_template.git

# Accessing the project directory
$ cd flutter_app_template

# Installing the dependencies
$ flutter pub get

# Optional configuration (API_BASE_URL, SENTRY_DSN)
$ cp .env.example.json .env.json

# Running the project (extra arguments go to flutter run, e.g. -d <device>)
$ bash scripts/run.sh

# Checking and testing
$ bash scripts/analyze.sh
$ bash scripts/test.sh
```

Any e-mail and a password of 8 or more characters sign in, because the
authentication is fake.

### Building

`scripts/build.sh` builds a release artefact and reads `.env.json` when it
exists. Extra arguments go straight to `flutter build`.

```bash
$ bash scripts/build.sh apk
$ bash scripts/build.sh appbundle
$ bash scripts/build.sh ipa
```

Without the script, pass the configuration yourself:

```bash
$ flutter run --dart-define-from-file=.env.json
$ flutter run --dart-define=API_BASE_URL=https://api.yourapp.com
```

## Contact

If you have any questions or suggestions about the project, open an
[issue](https://github.com/Anderson-Andre-P/flutter_app_template/issues) or get in touch. Thank you for your
interest and support for the project!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## License

This project is licensed under the MIT License. Be sure to read the
[LICENSE](LICENSE.md) file for more details. The Inter font is under the
[SIL Open Font License](assets/fonts/OFL.txt).

<a href="#top">Back to top</a>

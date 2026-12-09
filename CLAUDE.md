# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

**Spectra** — an Android + iOS app that shows what is inside the phone:
hardware (CPU and its cores, GPU, memory, storage, battery, display, cameras,
thermal), live sensors and system (software, device, network, wireless, apps,
capability checks). Built from the Flutter app template: feature-first Clean
Architecture, Bloc, DI, typed errors, a light/dark design system (tokens +
widgets) and go_router.

Readings are **real**: `core/platform/device_channel.dart` talks to a Kotlin
channel (`android/.../DeviceChannel.kt`, contract in
`docs/native-contract.md`); a value the phone cannot give is `null` and the UI
shows "—". iOS has no native side yet and shows the unavailable state. The app
opens on a branded splash (`features/splash`), then four tabs: Dashboard
(a dashboard of live charts for CPU, GPU, RAM, battery and temperatures),
Hardware, Sensores, Sistema. On Android a foreground service records those
readings every 10 s into an app-private file (last 70 min) so the charts
show the time the app was closed; Settings › Dados › "Histórico em segundo
plano" turns it on or off. No backend, no login, no flavors.

## Skills

Project skills live in `.claude/skills/` and load by task; their project
values are in `.claude/skill-config/`. The golden rules below stay here
because they must hold even when a skill is not loaded.

| When you are… | Use the skill |
|---|---|
| creating a new feature (generates the slice, DI and route) | `new-feature-scaffold`, then `check-layers` |
| creating or moving a feature, adding a file, wiring DI | `flutter-clean-architecture`, then `check-layers` |
| writing a Bloc, event or state | `flutter-bloc-state` |
| overlapping events (search as you type, debounce, double submit, polling) or heavy work that freezes the UI | `flutter-concurrency` |
| work that must pause/resume as a screen is seen, app background/foreground, drafts that survive the process being killed, permissions changed in settings, back button | `flutter-lifecycle` |
| writing a usecase, repository, entity, model or JSON mapping, or handling decimals | `dart-result-and-models` |
| choosing `T` vs `T?`, writing or reviewing a `!`, `late`, `?? ''` or `as T` | `dart-null-safety` |
| adding local persistence, an outbox or sync (adds sembast/sqflite first) | `flutter-offline-first` |
| writing a screen or widget (strings, colours, spacing, assets) | `flutter-ui-constants` |
| making a screen or widget accessible (screen reader, tap targets, text scale, contrast) or auditing it | `flutter-accessibility` |
| writing or fixing a test | `flutter-testing-conventions` |
| reviewing a diff or PR for Dart quality (naming, errors and logs, switch, widget hygiene) | `flutter-dart-style` |
| starting a new app from this template (rename, remove examples) | `new-app-bootstrap` |
| adding, swapping, removing or upgrading a package (pubspec) | `flutter-packages` |
| committing | `git-commit-conventions` |
| before handing work back | `check-layers` + `audit-golden-rules` (python3 scripts; baselines in `.claude/skill-config/`) |

## Golden rules

1. **Dependency flow.** `domain` imports only the Dart SDK, `package:equatable`
   and pure-Dart `core/` files (`core/error`, `core/usecase`, `core/utils`)
   — never `data`, Flutter or a plugin. `data` implements `domain`
   interfaces. `presentation` depends on `domain` and `application`, never
   on `data`. No feature imports another feature, and features never import
   `lib/app`. `core/` never imports a feature — except `core/di`, the
   composition root.
2. **Bloc is the only state manager.** Every state holder — feature-level or
   screen-local UI state — is a `Bloc` (events in, states out). No Cubit, no
   `provider`, no `ChangeNotifier`. Widgets read blocs through
   `BlocProvider`, never through `sl` directly.
3. **Usecases never throw.** They return the sealed `Result<T>`
   (`Success` / `ResultFailure`); repositories throw `AppException`s and
   `mapExceptionToFailure` turns them into `Failure`s.
4. **No literals in widgets.** User-facing strings go to per-feature
   `*_strings.dart` (shared ones in `core/constants/strings/`); colours,
   spacing, radius, sizes, durations and text styles come from
   `core/theme` (`context.colors`, `AppSpacing`, `AppRadius`, `AppSizes`,
   `AppDurations`, `AppTypography`); asset paths from
   `core/constants/assets/`. Screens are built from `core/widgets`.
   Sizes follow the screen through `flutter_screenutil_plus`, but only
   inside the tokens (`.w` widths, `.r` heights, radii and spacing, `.sp`
   fonts, on the 390 × 844 `AppScreen.designSize`, the FigCraft frame size;
   never `.h`, so a taller screen does not stretch a box): a widget writes
   `AppSpacing.lg`, never `16.w`. Tokens are getters, so they are not `const`.
5. **Both themes, always.** Light and dark differ only in colours
   (`AppColors.light` / `AppColors.dark`) and shadows (dark has none). Every
   new widget is checked in both.
6. **`fromJson` / `toJson` are hand-written** in `data/` models — no code
   generation.
7. **Never invent a dependency version.** Only what is in `pubspec.yaml`.
   Adding a dependency requires asking the human first.
8. **Everything in English** — code, comments, agent docs. User-facing copy is
   pt-BR. Commit messages in English, one atomic change each.
9. **Before claiming work done:** `bash scripts/analyze.sh` clean,
   `bash scripts/test.sh` green, `check-layers` and `audit-golden-rules`
   report nothing new.

## Adding a feature

1. `lib/features/<feature>/{domain,data,application,presentation}` — entity
   and repository interface in `domain`, implementation in `data`, usecases in
   `domain/usecases`, Blocs in `application`, pages/widgets/strings in
   `presentation`.
2. `lib/features/<feature>/<feature>_feature.dart` with
   `void register<Feature>Feature(GetIt sl)`; call it from
   `setupDependencies` in `lib/core/di/injection_container.dart`.
3. Add the path to `lib/app/navigation/app_routes.dart` and a `GoRoute` in
   `app_router.dart` (create the page's Bloc there with `BlocProvider`, pass
   navigation in as callbacks).
4. Tests mirror `lib/` under `test/`.

## Guardrails

`.claude/settings.json` enforces the mechanical ones: confirmation before
destructive git commands, `flutter build`, `flutter clean`, `dart fix` and
dependency changes; branch creation, merges, rebases, pushes, emulator
launches and device integration tests are denied; `.claude/hooks/` blocks
attribution trailers and PRs into anything but `prAllowedBases`. The rest:

- **Scope discipline.** Only modify files the current task requires.
- **Never start `flutter run`, emulators or device tests on your own.**
- **Commit locally**; pushing, branches and promotion are the human's.

## Commands

```bash
flutter pub get
bash scripts/run.sh                 # flutter run — human only
bash scripts/analyze.sh             # format check + analyze
bash scripts/test.sh                # tests + per-feature summary
bash scripts/build.sh apk           # apk | appbundle | ipa
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
python3 tool/validate_skills.py
```

## Where things live

```
lib/
  main.dart            bootstrap: DI, router, runApp
  app/                 App (theme, pt-BR) + navigation/ (routes, router)
  core/                constants/ di/ error/ platform/ theme/ usecase/ utils/ widgets/
  features/
    splash/            branded splash, then the tabs
    home/              shell with the bottom navigation (four tabs)
    device/            everything the phone reports: domain (entities, repository,
                       usecases), data (channel models), application (blocs),
                       presentation (overview, hardware, sensors and system pages)
    settings/          preferences, help, legal; the background-history switch
android/.../app/spectra/  Kotlin collectors behind the device channel;
                          device/HistoryService.kt + HistoryStore.kt keep the history
assets/                images/ (icon + splash sources) vectors/ fonts/
docs/native-contract.md   the channel contract between Dart and Kotlin
scripts/  tool/  .claude/  .githooks/
```

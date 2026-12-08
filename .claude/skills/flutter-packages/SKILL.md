---
name: flutter-packages
description: Use when about to add, install, replace, swap, migrate away from, remove, upgrade or downgrade a package or dependency in this Flutter app — editing pubspec.yaml, running flutter pub add/remove/upgrade, choosing between two pub.dev packages, wrapping a plugin (HTTP client, storage, image cache, picker, scanner, analytics, maps, UI library…), using a package that is declared but not yet imported, or when analyze reports depend_on_referenced_packages.
metadata:
  version: "1.0"
  scope: project
---

# flutter-packages

A package is a **liability the app chooses to carry**. Every one lives behind
a seam the app owns, so adding it touches one adapter and swapping it touches
one adapter plus DI — never a Bloc, a usecase or a screen.

One skill covers add, swap, remove and upgrade because they share the same
rules: ask first, take the version from pub, confine the import to one
adapter, verify with the same checks. A swap is just "add the new one" +
"remove the old one" with a contract test in between.

## Non-negotiables

1. **Ask the human before any dependency change** (CLAUDE.md rule 7).
   `.claude/settings.json` already asks on `Edit(pubspec.yaml)`,
   `flutter pub add|remove|upgrade|downgrade`, `dart pub add|remove` (and the
   `fvm` variants) — that prompt is not the approval; the proposal below is.
2. **Never write a version from memory.** The constraint comes from
   `flutter pub add <pkg>` output, or the pub.dev page / API
   (`https://pub.dev/api/packages/<pkg>`) read in this session.
   If you cannot read either, write `<version from flutter pub add>` and say so.
3. **Only import what pubspec declares directly.** `flutter_lints` enables
   `depend_on_referenced_packages`: importing a transitive package (`rxdart`,
   `bloc`, `http_parser`, `path`, `collection`…) fails `bash scripts/analyze.sh`.
   Need it? It is a new dependency — ask. Test-only → `dev_dependencies`.
4. **One adapter per package.** Its import appears in one file (or one small
   folder), plus `lib/core/di/injection_container.dart` or the feature's
   `register<Feature>Feature` when the package object is constructed there.

## Before adding: is it needed?

Answer in order; stop at the first yes.

1. Does the Dart/Flutter SDK do it (`dart:convert`, `dart:io`, `material_ui`,
   `Image.network`, `showDatePicker`…)?
2. Is a package **already in `pubspec.yaml`** that does it? Some are declared
   but not imported yet (SDK entries such as `flutter_localizations` also
   show up) — list them with
   `for p in $(sed -n '/^dependencies:/,/^dev_dependencies:/s/^  \([a-z_0-9]*\):.*/\1/p' pubspec.yaml); do rg -q "package:$p/" lib || echo "$p"; done`.
   Using one still means writing its adapter.
3. Is it < ~50 lines of own, testable code (a debounce, a mask, a formatter —
   see `lib/core/utils/`, `lib/core/bloc/event_transformers.dart`)?

Otherwise vet it on pub.dev and propose it.

### Vetting checklist (pub.dev page + README + changelog)

| Check | Reject / flag when |
|---|---|
| Publisher | unverified publisher and few likes, when a verified/flutter.dev alternative exists |
| Maintenance | last release > 12 months, open issues ignored, "discontinued" badge |
| Platforms | Android **and** iOS not both listed (web/desktop do not matter) |
| SDK | does not support Dart 3 / the `sdk: ^3.13.0` and `flutter: ">=3.47.0"` in pubspec |
| License | not BSD/MIT/Apache (GPL/AGPL/none → stop and tell the human) |
| Native setup | raises Android `minSdk` (`android/app/build.gradle.kts` uses `flutter.minSdkVersion`), iOS target above 13.0 (the real value is `IPHONEOS_DEPLOYMENT_TARGET` in `ios/Runner.xcodeproj/project.pbxproj`; the `ios/Podfile` platform line is commented out), needs `AndroidManifest.xml` permissions/`<queries>`, `Info.plist` usage strings (`NS…UsageDescription`, pt-BR text), Gradle/Kotlin/CocoaPods changes |
| Weight | pulls a heavy transitive tree, a second HTTP/state/DI stack, or code generation (rule 6: no `build_runner` for JSON) |
| Permissions | requests a runtime permission itself (camera, location, photos) — say so; one owner per permission, never prompt twice with `permission_handler` on top |
| State/DI | brings its own state manager (provider, Riverpod, GetX) → reject (rule 2) |

### The proposal (send this, then wait)

```
Proposta de dependência
- Pacote: <name> (<publisher>), constraint: <from flutter pub add / pub.dev, read now>
- Para quê: <need>; por que não SDK / pacote existente / código próprio: <one line>
- Alternativas: <pkg B — why not>, <pkg C — why not>
- Plataforma: minSdk <n>, iOS <n>, permissões <list>, Info.plist <keys>
- Onde fica: <adapter path> atrás de <interface>
- Remove algo? <old package / none>; migração de dados: <yes/no — plan>
```

Several open decisions (which replacement, gallery + camera?, migrate data?)
go in the same message — one round trip, not a wall of questions.

## Where a package may be imported

| Package kind | Allowed in | Never in |
|---|---|---|
| Infrastructure (HTTP, storage, DB, picker, scanner, location, analytics, crash reporting, platform info) | **one** adapter: `lib/core/<area>/` when shared (as `core/network/api_client.dart`, `core/storage/prefs/`, `core/storage/secure/`, `core/logging/debug_app_logger.dart`, `core/monitoring/monitoring.dart`), else `lib/features/<f>/data/` | `domain/`, `application/`, `presentation/`, other features |
| UI / rendering (image cache, svg, charts, fonts) | a wrapper widget in `lib/core/widgets/` (or `core/theme/` for fonts) that takes app types | feature pages directly |
| Live platform view (camera/scanner preview, map, video player, webview) | a wrapper widget in `lib/core/widgets/` exposing app callbacks/enums (`onCode: ValueChanged<String>`, an app error enum); one-shot calls without a view (pick, read location) are infrastructure | feature pages directly |
| Framework (`material_ui`, `flutter_bloc`, `equatable`, `go_router`, `get_it`, `flutter_screenutil_plus`, `intl`) | where CLAUDE.md already uses them (`get_it` only in DI/composition root; `equatable` is the one package domain may import; screenutil only inside theme tokens) | anything else is a swap of architecture — escalate |

Inside the adapter:

- Implement an **interface the app owns** (`abstract interface class` in
  core, or the feature's repository/datasource contract).
- **No package type crosses the seam**: return own types (`String`, entities,
  small DTOs/records), not `XFile`, `Response`, `Barcode`, `SharedPreferences`.
- **Catch the package's exceptions** (`PlatformException`, `DioException`,
  `ClientException`, `SocketException`, `TimeoutException`…) and throw an
  `AppException` subtype from `lib/core/error/app_exception.dart`
  (`NetworkException`, `ServerException`, `UnauthorizedException`,
  `StorageException`) so `mapExceptionToFailure` (`failure_mapper.dart`)
  keeps working. A user cancel is usually `null`/an empty result, not an
  error. A new failure kind → add the exception + failure + mapping together.
- A package **controller** (`ValueNotifier`/`ChangeNotifier`/stream based)
  stays private to its wrapper, created in `initState` and disposed in
  `dispose`; features never listen to it — what it reports goes into a Bloc
  event through the wrapper's callbacks (rule 2).
- Construct the package object in DI and inject it (as
  `ApiClient(client: sl(), …)` receives `http.Client`), so tests pass a fake.
- Register it in `setupDependencies` (core) or `register<Feature>Feature`.

Known debt, do not copy: `package_info_plus` is called directly in
`lib/features/settings/presentation/pages/settings_page.dart`.

## Workflow: add

1. Needed? → vet → proposal → **wait for approval**.
2. `flutter pub add <pkg>` (or `--dev`); commit `pubspec.yaml` **and**
   `pubspec.lock` (and `ios/Podfile.lock` once it exists and is tracked). Keep pubspec's
   section comments (`# Rede`, `# Storage`, `# UI`…) — move the line under the
   right one.
3. Native setup from the package README for **the resolved version**.
4. Interface (if new) → adapter → DI → usecase/Bloc use the interface.
5. Tests: adapter test with the package faked/mocked (mocktail), usecase and
   Bloc tests against the interface only.
6. Guard — confine the import to its adapter in
   `.claude/skill-config/audit-golden-rules.json` (rel paths are from `lib/`;
   the match is a substring of the import URI):
   ```json
   "forbiddenImportPrefixes": ["package:<pkg>/"],
   "allow": [{"rule": "no-forbidden-import", "file": "core/<area>/<adapter>.dart",
              "contains": "package:<pkg>/", "reason": "the <pkg> adapter"}]
   ```
   (add a second `allow` for `core/di/injection_container.dart` if DI builds
   it). The packages already isolated — `http`, `shared_preferences`,
   `flutter_secure_storage`, `logger`, `sentry_flutter` — are guarded this
   way; a new infrastructure package joins the list in the same change.
7. Verify (below), update README "Technologies" lists (`README.md`,
   `README-pt-BR.md`) when the human agrees.

## Workflow: swap A → B

0. **Is the swap needed?** If A has zero imports in `lib/`, this is just
   *remove A* + *add B* (no contract test — there is nothing to compare). If
   A's problem is fixed in a newer major, offer *upgrade A* as an option.
1. **Inventory**: `rg -n "package:<a>/" lib test` and `rg -n "<a>" pubspec.yaml README.md README-pt-BR.md docs .claude`.
   Every hit outside the adapter + DI is a leak to fix first.
2. Proposal (above) incl. **data migration**: does B read A's stored data
   (keys, files, cache dir)? Options: one-shot migration (keeps A one release),
   or accept the reset — the human decides.
3. **Contract test** for the interface: one test body run against both
   adapters (a `void runContract(Future<Iface> Function() create)` helper),
   green on A **before** writing B.
4. `flutter pub add <b>`; write `B…Impl implements <Interface>` **next to** A;
   contract test green on both. Callers unchanged — if a caller must change,
   the interface was leaking; fix the interface first.
5. Switch the registration in DI. Tests that mocked A's statics
   (`SharedPreferences.setMockInitialValues`) move to an in-memory fake or B's
   test hook.
6. Delete A's adapter and its test; `flutter pub remove <a>`.
7. `rg -n "package:<a>/" lib test` → **zero**. Add `"package:<a>/"` to
   `forbiddenImportPrefixes` (no `allow` entry) so it cannot come back.
8. Update docs that name A (READMEs, skills). Verify.

Suggested commits (local, English, atomic, one scope each):
`test(storage): adiciona teste de contrato do PreferencesStorage` →
`build(deps): adiciona <b>` → `refactor(storage): troca <a> por <b> no PreferencesStorage` →
`build(deps): remove <a>` → `docs(readme): atualiza tecnologias`.
Each commit must pass analyze + test on its own.

## Workflow: remove

`rg` inventory → delete the adapter or migrate callers to an existing seam →
remove DI registration, native config it alone needed (permissions,
`Info.plist` keys, `<queries>`) → `flutter pub remove` → zero imports →
forbid in audit config → docs → verify. Commit `build(deps): remove <pkg>`.

## Upgrades

Patch/minor inside the caret: `flutter pub upgrade <pkg>` (ask) + verify.
**Major** (`^2` → `^3`): read the changelog's breaking changes, re-run the
vetting rows for native setup and SDK, adapt only the adapter, verify.
Never bump several majors in one commit.

## Verify (every workflow)

```bash
bash scripts/analyze.sh
bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
rg -n "package:<pkg>/" lib test      # only the adapter, DI and their tests
```

Native changes (permissions, minSdk, pods) cannot be proven by tests — say so
and ask the human to run the app on both platforms; never start `flutter run`
or an emulator yourself.

## Red flags

| You are about to… | Instead |
|---|---|
| write `foo: ^1.2.3` from memory | `flutter pub add` after approval, or a placeholder |
| edit pubspec / run `pub add` before the human said yes | send the proposal, wait |
| `import 'package:rxdart/…'` because it is "already installed" | it is transitive — ask to add it, or don't use it |
| import the package in a Bloc, page, usecase or entity | go through the adapter's interface |
| `on DioException` / `on PlatformException` outside the adapter | map to `AppException` inside the adapter |
| return `XFile`/`Response`/package model from a repository | return an entity, path or own DTO |
| replace A with B in place, same commit, no test before | contract test on A first, B beside A, then switch |
| leave `package:<old>/` in a test or the README | zero `rg` hits, forbid it, update docs |
| add a package that brings provider/GetX/codegen | reject; it breaks rules 2 and 6 |
| forget `Info.plist` usage strings / Android permissions | from the README of the resolved version, pt-BR copy |
| pick the replacement yourself when the dev did not name one | list 2–3 vetted options in the proposal |

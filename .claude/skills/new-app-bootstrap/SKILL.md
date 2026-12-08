---
name: new-app-bootstrap
description: Use when turning a fresh copy of this Flutter app template into a new app — renaming the Dart package, Android applicationId, iOS bundle id or the name shown on the device, removing the example screens and the demo grid on home, or when asked to "make it mine", "start a new app from the template", "rename the app" or check what is still left from the template.
compatibility: Requires python3 >= 3.9 (standard library only) and git. Template values live in .claude/skill-config/new-app-bootstrap.json.
metadata:
  version: "1.0"
  scope: project
---

# new-app-bootstrap

Turns the template into a named app in a fixed order, with one script doing
the mechanical renames and reporting what is still left. Everything the human
must decide or own is collected and handed back, never guessed.

## 1. Ask first (one message)

Run `python3 .claude/skills/new-app-bootstrap/scripts/bootstrap.py check`
first. If it prints `BLOCKER`, this folder is the template's own repository:
change nothing and tell the human to create the app's repository from the
template ("Use this template" on GitHub), clone it and open the session there.
If the human says this copy already is the new app, `origin` still points at
the template: they repoint it (`git remote set-url origin <new-url>`) before
you go on; `rename --apply` refuses until then.

Then send one message with every question. Two **block** the work (do not
start without an answer, even if the human is in a hurry); the rest take the
default when unanswered:

| Ask | Blocks? | Default / why |
|---|---|---|
| **Application / bundle id** (`com.company.app`) | Yes | Never invent the company part: the id is permanent once the app is in a store. Lowercase, no hyphens. |
| **Display name** | Yes, unless given | Launcher label, `App.title`, `CFBundleDisplayName`. |
| **Dart package** | No | Derived from the name (`Agenda Pet` → `agenda_pet`). |
| **`pubspec.yaml` `description:`** (pt-BR) | No | One line describing the app. |
| **Keep or remove the example screens?** If removed, what goes on home | No | Keep. If removed: the greeting plus an `AppEmptyView` placeholder. |
| **README / README-pt-BR**: rewrite for the app, or keep? | No | Keep. |
| **`LICENSE.md` holder** | No | Keep. |

The final report names every default you used.

## 2. Rename (script)

```bash
S=.claude/skills/new-app-bootstrap/scripts/bootstrap.py
python3 $S rename --name "Agenda Pet" --app-id com.company.agendapet            # dry run
python3 $S rename --name "Agenda Pet" --app-id com.company.agendapet --apply    # write
flutter pub get
```

It changes, and nothing else: `pubspec.yaml` `name`; every
`package:<old>/` import in `lib test integration_test tool`; Gradle
`namespace` and `applicationId`; `MainActivity.kt` (moved to the new package
folder, `package` line fixed, empty folders removed); `android:label`; the six
`PRODUCT_BUNDLE_IDENTIFIER`s (app and `RunnerTests`); `CFBundleDisplayName`
**and** `CFBundleName` (package, max 15 chars); `App.title`; the
`PackageInfo` mocks (`appName`, `packageName`) in tests. If any template value
is missing it reports it and writes nothing; `--apply` also refuses to run
(exit 3) in the template's own repository.

Do not use the global `rename` tool or `change_app_package_name` instead, nor
the `sed` recipe in the README: the first installs a global package, and all
of them skip `CFBundleName`, the test mocks or `MainActivity.kt`. Then set
`description:` in `pubspec.yaml` by hand; it goes in the rename commit.

## 3. Remove the examples (only if the human said so)

One commit, because these only compile together:

1. `git rm -r lib/features/examples test/features/examples`
2. `lib/core/di/injection_container.dart`: drop the import and `registerExamplesFeature(sl)`.
3. `lib/app/navigation/app_routes.dart`: drop the "Example screens" block, `statementItem()` and `transferDone`.
4. `lib/app/navigation/app_router.dart`: drop every `features/examples` and `home_demo.dart` import, the `transferDone` route, `_exampleRoutes` and `_openDemo`; the home route becomes `const HomePage()`.
5. `git rm lib/features/home/presentation/home_demo.dart`; `HomePage` loses `onOpenDemo` and the grid (keep the greeting, use `AppEmptyView`); `home_strings.dart` keeps `tabHome`, `tabSettings`, `greeting`, gets placeholder copy (pt-BR) and loses every demo string. Do not put the app name in `HomeStrings`: it would duplicate `App.title`, which a feature cannot import.
6. Rewrite `test/features/home/home_page_test.dart` for the new home, both themes. Do not delete tests to make the suite pass.
7. `grep -rn "examples\|HomeDemo\|home_demo\|transferDone\|ExamplesStrings" lib test` is empty.

Load `flutter-clean-architecture`, `flutter-ui-constants` and
`flutter-testing-conventions` for this step.

## 4. Docs and agent files

- `CLAUDE.md` and `AGENTS.md` (English): the project is now the new app, built
  from the template; drop the demo grid sentence and the `examples/` line if
  removed.
- `docs/design-system-backlog.md` step 4 points at `lib/features/examples`:
  change it to "a screen of the app" when the examples are gone.
- README files: whatever the human chose in step 1. `LICENSE.md` holder: ask.

## 5. Verify, commit, hand back

```bash
python3 $S check          # must exit 0 (see below)
bash scripts/analyze.sh && bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
```

`check` exits 1 for a `BLOCKER` or any line under **Template leftovers in
code/native files**; fix those. It exits 0 while **Template mentions in docs**
and **Open to-dos** remain: docs are fine when the human chose to keep them,
and the to-dos go in the final report.

Commit (local, English, atomic, one scope each; follow `git-commit-conventions`)
**right after each step**, once analyze and tests pass: the rename (imports
and `name:` only compile together), then the examples removal, then docs.
Step 3 deletes files step 2 rewrote, so committing everything at the end
cannot be split. Never `flutter run`, build, push or create branches.

The final report lists every item under **Open to-dos** from `check` as the
human's job, and always adds the brand colours (which `check` cannot detect),
the first device run (`bash scripts/run.sh`) and `cd ios && pod install` if
iOS fails to build:

| `check` to-do | Owner action |
|---|---|
| `DEVELOPMENT_TEAM` is the template author's | Set their team in Xcode → Signing |
| Release signed with the debug key | Create an upload keystore and `signingConfigs.release` |
| `.env.json` missing | `cp .env.example.json .env.json`, fill values (git-ignored) |
| Commit hook off | `git config core.hooksPath .githooks` (you may run this one) |
| Launcher icon | A 1024×1024 PNG, then a `flutter_launcher_icons` config |
| Brand | Replace `AppColors.light` / `AppColors.dark` |

## Common mistakes

| Mistake | Effect |
|---|---|
| Renaming inside the template repository | The template is lost; ask step 1 first |
| Editing only `CFBundleDisplayName` | iOS still reports `flutter_app_template` as the bundle name |
| Splitting the import rewrite from the `name:` change across commits | That commit does not compile |
| Leaving `PackageInfo` mocks with the template values | Settings tests show a name the app no longer has |
| Configuring signing, team or icons yourself | They need the human's keys, account and artwork |

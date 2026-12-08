---
name: new-feature-scaffold
description: Use when creating a new feature in this Flutter app — a new folder under lib/features with its entity, repository, usecase, Bloc and screen — such as "cria uma feature de X", "add a screen that lists Y", "new feature with fake data", or when a new screen needs its own data, DI registration and route.
compatibility: Requires python3 >= 3.9 (standard library only) and the Dart SDK on PATH for formatting.
metadata:
  version: "1.0"
  scope: project
---

# new-feature-scaffold

Generates a whole feature as a vertical slice that compiles, passes
analyze and has tests in every layer. It also wires the feature into DI and
`AppRoutes`. You then add the route, link the screen and shape it to the
request.

The slice is a **list screen over fake data**: entity → repository interface →
`Get<Plural>` usecase → hand-written model → fake repository → list Bloc
(`ViewStatus` loading / ready / failure) → page with loading, error with
retry, empty state and list → `register<Feature>Feature`. Most features start
this way. For a form or detail screen, generate the slice and add the extra
screen by hand on top of it.

## 1. Decide the inputs

| Input | Rule |
|---|---|
| `--feature` | snake_case folder, the noun of the area (`pets`, `pet_care`) |
| `--entity` | PascalCase singular (`Pet`); `--plural` when it is not `<Entity>s` (`People`) |
| `--field name:Type` | Repeatable. `String`, `int`, `bool` or `DateTime`; `id: String` is added for you. The first `String` is the list title, the second the subtitle. Money and quantities: `int` cents or units, never `double` |
| `--title` | Screen title in pt-BR (`'Meus pets'`) |
| `--path` | pt-BR path. Under `AppRoutes.home` (`/inicio/pets`) keeps the bottom bar; top-level (`/consultas`) hides it |

Ask the human only for what the request leaves open and changes the result,
such as the fields. Pick names yourself and state them in the report.

## 2. Generate

```bash
S=.claude/skills/new-feature-scaffold/scripts/scaffold.py
python3 $S --feature pets --entity Pet --title "Meus pets" --path /inicio/pets \
  --field name:String --field species:String            # dry run
python3 $S ... --apply                                   # write + dart format
```

It refuses, and writes nothing, if the feature folder exists, the path or
constant is taken, or DI has no anchor. It prints a `GoRoute` and two
imports at the end.

## 3. Finish the wiring (by hand)

1. **Route.** Paste the printed `GoRoute` and imports into
   `lib/app/navigation/app_router.dart` where the output says. A nested route
   uses the relative segment (`'pets'`). If the home route reads
   `routes: _exampleRoutes`, write `routes: [GoRoute(...), ..._exampleRoutes]`;
   never add to `_exampleRoutes`, which is deleted with the examples. The Bloc
   is created there, with `BlocProvider` and the start event.
2. **Link from the screen that opens it.** Pages never navigate: add a
   callback (`onOpenPets`) to that page and pass
   `() => context.push(AppRoutes.pets)` from the router. For the home: a
   required `onOpenPets` on `HomePage`, and a card (`AppCard`, a
   `static const` key on `HomePage`) in its own section **above** the demo
   groups. Update `test/features/home/home_page_test.dart` for the new
   argument and add a tap test. Never use the `HomeDemo` enum: it belongs to
   the disposable examples and goes away with them.
3. **Tab or pushed screen.** The page has `AppTopBar(showBack: true)`. Set it
   to `false` if the feature becomes a tab of the shell.

## 4. Shape it to the request

- Replace the sample data in the fake repository with plausible pt-BR data,
  and the generic empty-state copy and `Icons.inbox_outlined` with ones that
  fit the feature.
- A field with a fixed set of values, such as a species, becomes a domain
  `enum`. Its labels go in `<feature>_strings.dart`; change the entity,
  model, fake data and tests together. The model stores `value.name`; decide
  what an unknown name does (a fallback such as `other` when the enum has
  one, otherwise throw `ServerException`) and test it.
- Add a flow test (`test/features/<feature>/<feature>_flow_test.dart`, like
  `test/app/app_flow_test.dart`): real DI, signed in, tap the link, see the
  list. It is the only test that covers DI, route and link together.
- Extra copy goes to `<feature>_strings.dart`; widgets come from
  `core/widgets`; tokens only (`flutter-ui-constants`).
- Update the generated tests when you change behaviour. Do not delete them to
  get green (`flutter-testing-conventions`).
- `application/view_status.dart` is the feature's own copy, because features
  cannot import each other. Keep it.

## 5. Verify and commit

```bash
bash scripts/analyze.sh && bash scripts/test.sh
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
```

Read exit codes from the commands themselves, not through a pipe: the shell
is zsh, where `${PIPESTATUS[0]}` is empty
(`verify_before_commit.py` does it for you).

Commit locally, in English, atomic, following `git-commit-conventions`, in an
order where each commit compiles:

1. `feat(<feature>): ...` covers `lib/features/<feature>`, its unit, Bloc and
   page tests, the DI registration and the `AppRoutes` path.
2. `feat(<screen that links>): ...` covers the `GoRoute` and the link in
   `app_router.dart`, the linking page, its strings and test, and the flow
   test.

## Common mistakes

| Mistake | Effect |
|---|---|
| Writing the slice by hand | Slower, and the layers drift from the rest of the app |
| Adding the new screen to `HomeDemo` | It disappears when the examples are removed |
| `context.push` inside the page | Breaks the rule that pages get navigation as callbacks |
| `double` for money or quantities | Precision loss; use `int` cents or units (`dart-result-and-models`) |
| Importing `ViewStatus` from another feature | `check-layers` fails: cross-feature import |
| Forgetting `showBack: false` on a tab | A back arrow on a root screen |

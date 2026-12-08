---
name: flutter-dart-style
description: Use when reviewing a Dart or Flutter diff or pull request for code quality, when asked "is this idiomatic?", "clean this up" or for a code review, or when writing a file that others will copy — naming and abbreviations, error handling and logging (catch, rethrow, stack traces, personal data in logs), switch exhaustiveness over enums and sealed classes, records versus classes, widget hygiene (helper methods, dispose, BuildContext after await, list keys and builders), doc comments.
metadata:
  version: "1.0"
  scope: portable
---

# flutter-dart-style

The craft layer below architecture. Where a project rule exists (the golden
rules, `flutter-bloc-state`, `flutter-ui-constants`, …) it wins; this is what
the analyzer does not tell you. Null safety (`?`, `!`, `late`, promotion) has
its own skill, `dart-null-safety`.

## Leave the machine's work to the machine

`bash scripts/analyze.sh` runs `dart format` and `flutter analyze` with
`flutter_lints` + `strict-casts`, `strict-inference`, `strict-raw-types`,
`avoid_print`, `prefer_const_constructors`, `prefer_final_locals`,
`require_trailing_commas` and `unawaited_futures`. It already reports, among
others: `throw e` inside a catch (`use_rethrow_when_possible`), an empty
`catch`, `context` after an `await` in the common shapes
(`use_build_context_synchronously`), `var x = []` with no type
(`inference_failure_on_collection_literal`), a missing `key` parameter, a
missing `const`, `print`. **Do not spend a review comment on these** — run the
script and let it fail. Review meaning: names that mislead, errors that
vanish, shapes that will break on the next change.

## Naming

- **No abbreviations** except the ones more common than the word (`id`,
  `url`, `http`, `json`, `db`). `_noteController`, not `_noteCtrl`; `order`,
  not `o`; `line`, not `it`. One name per concept in a file.
- **Booleans read as assertions**: `isValid`, `hasItems`, `canSubmit` —
  never `getIsValid()`, `valid()` or a verb. **No `get` prefix** on anything:
  a computed value is a getter.
- The **most descriptive noun goes last** (`pageCount`, `selectedOrderId`).
- `toX()` builds a new object; `asX()` returns a view over the same data.
- Constants are `lowerCamelCase` (`maxRetries`), never `SCREAMING_CAPS`.

## Errors and logs

- **Catch the type you can act on**: `on AppException catch (e, s)`. A bare
  `catch (e)` also swallows `Error`s — bugs that should crash in debug. The
  one deliberate exception is the usecase boundary, which catches everything
  and returns `ResultFailure(mapExceptionToFailure(e))` (see
  `dart-result-and-models`); anywhere else a bare catch is a finding.
- **Keep the stack trace**: `catch (e, s)` and pass `s` on — to
  `AppException(…, cause: e, stackTrace: s)` across a layer, to the logger
  when logging. `rethrow` when you only observe.
- **Log through the injected `AppLogger`** with
  `error: e, stackTrace: s` and a message that names the operation and an
  id (`'submit order ${order.id} failed'`). In a widget there is no logger:
  the Bloc or the repository logs.
- **Never log personal data or secrets**: e-mail, CPF, phone, name, address,
  tokens, payment data, full request bodies. Every log line can reach
  Sentry. Log the id instead.
- Throw `AppException` subtypes (recoverable) — never a `String`, never a raw
  `Exception('…')` from `data`. `Error`s (`StateError`, `ArgumentError`) mark
  bugs and are not caught.

## Switch, sealed types, records

- **No `default:` or `_ =>` when switching over an enum or a sealed class.**
  List every case: a new status then fails to compile instead of silently
  showing the wrong text. `exhaustive_cases` only covers some shapes; a
  wildcard defeats it everywhere.
- Destructure in the pattern (`Success(:final value) =>`) instead of `as`
  casts or a second lookup.
- **A record only for an anonymous pair that never leaves the file**
  (`final (width, height) = measure();`). Once it crosses a layer, gains a
  third field or needs a name in a doc comment, make it a class.

## Widgets

- **A private widget class, not a `Widget _buildHeader()` method.** A helper
  has no element of its own: it rebuilds with its parent and can never be
  `const`. Split a long `build()` into `class _Header extends StatelessWidget`.
- **Dispose what the `State` creates**: `TextEditingController`,
  `ScrollController`, `FocusNode`, `AnimationController`, `StreamSubscription`,
  `Timer`. A field with `dispose()`/`cancel()` and no `dispose` override is a
  leak. Delete controllers nothing reads.
- **After an `await` in a `State`, check `if (!mounted) return;`** before
  touching `context` — the lint misses shapes like a callback that captured
  `context`. Better: let the Bloc do the async work and react in a
  `BlocListener` (navigation and snackbars come in as callbacks).
- **A list whose length comes from data uses `ListView.builder` /
  `SliverList.builder`**, and each item gets a `ValueKey(item.id)` when the
  list can reorder, insert or remove — otherwise state (a checkbox, an
  expanded tile, a text field) stays at the old position.
- No work in `build()` beyond reading state: no sorting a large list, no
  parsing, no `sl`.

## Members and types

- `final` fields; initialising formals (`Foo(this.bar)`); `=>` for a single
  expression. No getter/setter that only wraps a field.
- Annotate return types, parameters, fields and top-level variables;
  leave locals with an initializer and lambda parameters to inference.
- Value objects extend `Equatable` (golden rules) instead of hand-written
  `==`/`hashCode`; never value equality on a mutable class.

## Comments

- A doc comment (`///`) on every public class and on a public member whose
  behaviour the signature does not show: what it throws, when it returns
  `null`, side effects, cost. Do not restate the parameter list.
- `//` comments say **why** (`// the API counts pages from 1`), never what the
  next line does. No file-path or author header comments.

## Reviewing: the output

One line per finding, most important first, grouped **Must fix** / **Should
fix** / **Nit**: `path:line — problem — fix`. Architecture and rule
violations (`check-layers`, `audit-golden-rules`, `flutter-bloc-state`) go
first; then this checklist:

1. A name abbreviated, misleading, or different from the one used above?
2. An error caught too broadly, swallowed, or logged without its stack trace?
3. Personal data or a secret in a log line?
4. `default:` / `_ =>` over an enum or sealed class?
5. A `Widget _buildX()` helper?
6. A controller, subscription or timer without `dispose`/`cancel`?
7. `context` after an `await` without `mounted`?
8. A data-driven list without `.builder` or without item keys?
9. A public API without a doc comment saying what a caller cannot see?
10. A record that left its file?

Then say which analyzer findings you left to `scripts/analyze.sh`.

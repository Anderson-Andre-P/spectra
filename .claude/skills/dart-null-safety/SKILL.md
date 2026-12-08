---
name: dart-null-safety
description: Use when deciding whether a Dart type, field, parameter or state should be nullable, when about to write or review a `!` (null assertion), a `late` field, a `?? ''` default or an `as T` cast, when an optional widget parameter, an optional JSON key, a route parameter or `state.extra` must be read, or when a "Null check operator used on a null value", LateInitializationError or "can't be unconditionally accessed because the receiver can be 'null'" error shows up.
metadata:
  version: "1.0"
  scope: portable
---

# dart-null-safety

Null safety is a **design** question before it is a syntax question. `?`
says "absence is a real, expected case here". `!` says "I promise this is
not null — crash otherwise". Most of the time the right answer is
**neither**: make the value non-null by construction, or let the compiler
prove it (promotion, patterns).

## The three choices

| Write | Meaning | Use when |
|---|---|---|
| `T` (non-null) | always present | **The default.** Required data, things with a sensible value from the start, anything you would otherwise `!` |
| `T?` | may be absent, and absence means something | optional JSON key, optional widget slot (`subtitle`, `onCancel`), "not chosen yet", lookup that can miss |
| `x!` | "I know better than the compiler" | only for an invariant the **framework** guarantees and the type system cannot see (table below) |

### Where `!` is acceptable

| Case | Why it cannot be null |
|---|---|
| `state.pathParameters['id']!` for a `:id` that is in the route's own path | go_router only matches the route when the segment exists |
| `match[1]!` for a capture group that is not optional in the regex | a successful match fills it |
| `Theme.of(context).extension<AppColors>()!` inside `theme_context.dart` | `AppTheme` always registers it; one place, not in widgets |

Each one sits next to the thing that guarantees it. Anywhere else a `!` is
a bug report waiting for its first null.

### Where `!` is a bug

| Shape | Instead |
|---|---|
| `if (caption != null) Text(caption!)` on a public field or `widget.x` | bind it: `if (caption case final text?) Text(text)`, or `final caption = this.caption;` first. Only a **private** `final` field (`_caption`) promotes after a check |
| `state.activity!` because `status == ready` "means" it is set | model the state so the compiler knows: sealed `ActivityLoaded(activity)`, or pattern-match `if (state.activity case final activity?)` |
| `json['name']!`, `map[key]!` | a nullable cast `as String?`, then decide: default, skip, or throw an `AppException` (see `dart-result-and-models`) |
| `state.extra! as Profile` | `switch (state.extra) { final Profile p => p, _ => null }` — `extra` is lost on a deep link or restore |
| `list.firstWhere(...)` with a crash-on-miss assumption | `list.where(test).firstOrNull` (in `dart:core`) and handle `null` |
| `int.parse(text)` on user input | `int.tryParse(text)` and handle `null` |
| `result!` after an `await` | the async call returns a non-null type, or the caller handles `null` |

## Getting a non-null value without `!`

- **Promotion.** A local variable or parameter promotes after `if (x != null)`,
  `if (x == null) return;`, `x ?? (throw …)`. Copy a field into a local first
  (`final onCancel = widget.onCancel;`). Private `final` fields of the same
  library promote too; public fields and getters never do.
- **Patterns.** `if (value case final v?)`, `switch (x) { final T v => …, null => … }`,
  `ProfileLoaded(:final profile) =>`. Inside a widget list:
  `if (user.nickname case final nickname?) Text(nickname)`. When the element
  is the nullable value itself, use the null-aware element: `[title, ?trailing]`
  (the `use_null_aware_elements` lint asks for it).
- **Sealed state instead of `status + nullable data`.** When a screen state
  is "loading / loaded with X / failed with message", a sealed hierarchy
  puts `X` only on the variant that has it, and an exhaustive `switch` makes
  `!` unnecessary. A flat state with `status` plus nullable fields is fine
  for forms; read its fields with a pattern, not `!`.
- **Required parameters.** If a widget or constructor cannot work without a
  value, it is `required T`, not `T?` plus a `!` inside.

## `late`

- **Good:** `late final _controller = TextEditingController(text: widget.initial);`
  (lazy, runs once, can read `widget`), or a field assigned in `initState`
  and read only after it.
- **Bad:** `late` to silence the compiler for a value that may never be set
  ("filled in when the request comes back"). That is `T?`, or a state
  variant. A wrong `late` fails at runtime with `LateInitializationError`,
  the same crash as `!`.
- Never `late` in a Bloc state, an entity or a model: they are immutable
  values built complete.

## `??` defaults

- Use `??` when the default is a **real value of the domain**
  (`json['tags'] as List? ?? const []`, `quantity ?? 1` when the contract
  says so).
- **Do not** write `?? ''` or `?? 0` just to make a nullable fit a
  non-nullable slot. In the UI it renders an empty line or a fake zero. In
  the data it hides a missing field. Hide the widget, show a placeholder, or
  fix the type upstream.

## Casts

Under `strict-casts`, `dynamic` needs explicit casts. `as T` throws a
`TypeError` when the value is missing or of another type. Use `as T?` for a
key that may be absent, and an `is` check or a type pattern when the type
itself varies. In `fromJson`, a `TypeError` that reaches the usecase becomes
`UnexpectedFailure`, so cast hard (`as String`) only the keys the contract
guarantees.

## Existing code

The template predates some of these rules: it has `if (x != null) … x!`
on widget fields, and `state.user!` / `state.activity!` guarded by a status
check. **New code follows this skill.** When you edit a function that has
one of those `!`, rewrite that one with a pattern or a local in the same
change. Do not mass-refactor unrelated files.

## Review checklist

1. Is every `?` an absence the domain really has? Otherwise make it non-null.
2. Is every `!` in the "acceptable" table, next to its guarantee? Otherwise
   rewrite it.
3. Any `late` that may never be assigned?
4. Any `?? ''` / `?? 0` standing in for a missing value?
5. Any `as T` on a key or `extra` that may be absent or of another type?
6. A state with `status` plus nullable data read with `!` → sealed state or
   a pattern.

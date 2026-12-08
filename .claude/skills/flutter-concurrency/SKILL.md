---
name: flutter-concurrency
description: Use when a Bloc handles events that overlap in time — search as you type, debounce, a slow request whose response arrives out of order, a double-tapped submit, a refresh timer or polling, a stream subscription — or when work freezes the UI (jank, dropped frames, a large JSON payload, parsing, image or PDF processing), or a test hangs on a Timer, an isolate or fakeAsync.
metadata:
  version: "1.0"
  scope: portable
---

# flutter-concurrency

Two separate problems:

1. **Overlap.** Events arrive while an earlier handler is still waiting. A
   Bloc runs handlers **concurrently** by default, so the reply to an old
   search can land *after* the new one and overwrite it. Fix it with the
   right **event transformer**, not with hand-written timers and request
   counters in each Bloc.
2. **Weight.** CPU work over one frame (~16 ms) on the UI isolate drops
   frames. Fix it with `Isolate.run` in the **data layer**.

`async`/`await` alone solves neither: it only waits.

## Overlap: pick a transformer per event

| The event is… | Transformer | Effect |
|---|---|---|
| a keystroke in a search field | `debounceRestartable(AppDurations.…)` | waits for a pause, runs only the last one, cancels the one in flight |
| a query, filter, tab or id that replaces the previous (load details of X) | `restartable()` | a new event cancels the handler in flight; its later `emit`s are dropped |
| a submit, a pull-to-refresh, a timer tick | `droppable()` | ignored while the previous one is still running — no double submit, no stacked refreshes |
| steps that must apply in order (increment, reorder, write queue) | `(events, mapper) => events.asyncExpand(mapper)` | one at a time, none lost |
| independent and order does not matter | default (concurrent) | — |

```dart
on<CatalogQueryChanged>(
  _onQueryChanged,
  transformer: debounceRestartable(AppDurations.searchDebounce),
);
on<CatalogRefreshTicked>(_onRefresh, transformer: droppable());
```

The transformers live in `lib/core/bloc/event_transformers.dart` (pure Dart
over `package:flutter_bloc`, no extra dependency), tested in
`test/core/bloc/event_transformers_test.dart`. A Bloc imports that file;
never re-implement one inside a Bloc. A missing shape (e.g. throttle) is
added there, with its test.

- **A transformer works per event type.** Two event types that race (a
  search and a refresh of the same list) either share one event class with
  a field telling them apart, or the slower one checks that the state it
  started from is still current before emitting.
- **No `rxdart` and no `bloc_concurrency`.** `rxdart` is only a transitive
  dependency, so importing it trips `depend_on_referenced_packages`.
  Adding either one is a dependency change, which needs the human's
  approval. The asset file already covers what they would give.
- **After an `await`, the world moved.** In a cancelled handler `emit` is a
  no-op (`emit.isDone` is true), but plain field writes still happen. Keep
  per-request data in the state or in locals, not in mutable Bloc fields.

## Timers, polling and streams

- **A timer only adds events.** Start it in a handler (`…Started`) or in
  the constructor, with a callback that does `add(const _Ticked())`. Cancel
  it in `close()`. Calling `emit` from a timer throws (see
  `flutter-bloc-state`).
- **Subscribe with `emit.forEach` / `emit.onEach`** inside a handler
  (usually with `restartable()`). Bloc cancels the subscription when the
  handler is restarted or the Bloc closes. Use a manual `.listen` only with
  a field that `close()` cancels.
- **Polling stops when nobody looks.** "While the screen is open" means the
  page's `BlocProvider` owns the Bloc, so `close()` stops the timer. To also
  pause while the page is not seen (app in the background, a page pushed on
  top, another tab selected), wrap it in `AppVisibilityListener` and add
  pause and resume events — see `flutter-lifecycle`.
- **Durations are named.** Debounce and refresh intervals go in
  `AppDurations` (add `searchDebounce`, `catalogRefresh`, … when the first
  one is needed) and reach the Bloc as a constructor parameter with that
  default, so tests can shorten them. Never a literal inside a handler.

## Weight: `Isolate.run` in the data layer

| Work | Where |
|---|---|
| network, storage, platform channels | `await` on the UI isolate (it is I/O, not CPU) |
| decoding / mapping a payload of hundreds of KB or more (thousands of items), parsing CSV, hashing, image or PDF bytes | `Isolate.run` in the repository or datasource |
| small lists, formatting one value | inline; an isolate costs ~ms to start |

```dart
@override
Future<int> importCatalog(String rawJson) async {
  final products = await Isolate.run(() => _decodeProducts(rawJson));
  await _local.replaceAll(products);
  return products.length;
}

// Top-level: the closure must capture only sendable data (the String),
// never `this` — a repository holds clients and plugins that cannot cross.
List<Product> _decodeProducts(String rawJson) => [
  for (final item in jsonDecode(rawJson) as List<dynamic>)
    ProductModel.fromJson(item as Map<String, dynamic>),
];
```

- Prefer `Isolate.run` (pure Dart) over `compute` (Flutter): the code stays
  importable from tests and from layers without Flutter.
- Keep plugins out of the spawned function. Platform channels in a
  background isolate need `BackgroundIsolateBinaryMessenger`, so fetch the
  data on the main isolate first and send only the bytes or string.
- The result comes back without a copy. The input is copied, so send the
  raw string, not a decoded map.
- Only the payloads you know are big need this. The shared HTTP client
  still decodes ordinary responses inline.

## Tests

- **Order races:** drive replies with `Completer`s. Complete the newer one
  first, then the older one, and assert the final state holds the newer
  result.
- **Debounce and timers:** `blocTest(…, wait: debounce + a little)`, or
  `fakeAsync` with `async.elapse(…)`. Build the Bloc *inside* the
  `fakeAsync` callback so its timers are fake, and `close()` it at the end.
- **Isolates never finish inside `fakeAsync` or a plain `testWidgets` body.**
  The reply arrives on the real event loop, which the fake zone never runs.
  Test the top-level function directly with a plain `test`, and in widget
  tests wrap the real call in `tester.runAsync`.
- A transformer change comes with a test in
  `test/core/bloc/event_transformers_test.dart`: copy the shape of the
  existing ones, which prove that the default handler lets the stale reply
  win and the transformer does not.

## Red flags

| You are about to… | Instead |
|---|---|
| keep `Timer? _debounce` and `int _latestRequest` in a Bloc | `debounceRestartable` / `restartable` on the event |
| `import 'package:rxdart/…'` or add `bloc_concurrency` | `lib/core/bloc/event_transformers.dart` |
| `emit` in a `Timer` or `.listen` callback | `add` an event; `emit.forEach` for streams |
| `jsonDecode` a multi-MB string in a repository | `Isolate.run` with a top-level function |
| call `Isolate.run(() => _parse(this.x))` | capture a local, not `this` |
| use `Isolate.run` inside `fakeAsync` | test the pure function; `tester.runAsync` in widgets |

---
name: flutter-lifecycle
description: Use when a screen must start, pause or resume work as it is shown, covered, left or its tab changes (polling, timers, streams, camera, video, location while visible), when the app goes to background or returns (refresh on resume, re-check session), when a permission may have been granted or revoked in the phone's system settings, when typed text or screen state vanishes after switching apps or Android kills the process, when the back button or predictive back must confirm leaving an unsaved form, or when writing initState, didChangeDependencies, didUpdateWidget, dispose, AppLifecycleListener, WidgetsBindingObserver, PopScope or a test that simulates background and foreground.
metadata:
  version: "1.0"
  scope: project
---

# flutter-lifecycle

Three lifecycles meet on every screen. Mixing them up is the bug:

| Lifecycle | Driven by | Signal in this template |
|---|---|---|
| **Widget `State`** | the framework rebuilding the tree | `initState` / `didChangeDependencies` / `didUpdateWidget` / `dispose` |
| **Route / screen** | go_router: push, pop, tab switch | `BlocProvider` in the `GoRoute` (open → close), `AppVisibilityListener` (seen → not seen) |
| **App / OS** | the phone: background, foreground, process killed, settings changed | `AppLifecycleListener` (inside `AppVisibilityListener`, or one in `lib/app/app.dart`) |

Blocs never see any of them directly: **widgets translate lifecycle into
Bloc events**. A Bloc never imports `WidgetsBinding`, `AppLifecycleState` or
a plugin (see `flutter-bloc-state`, `flutter-clean-architecture`).

## When X happens → do Y, in layer Z

| When… | Do | Where |
|---|---|---|
| the screen opens | add `…Started` once | `BlocProvider(create: … ..add(const …Started()))` in the `GoRoute` |
| the screen is popped | nothing: `BlocProvider` closes the Bloc, `close()` cancels timers/subscriptions | Bloc `close()` |
| the screen stops / starts being **seen** (background, page pushed on top, other tab selected) | add `…Paused` / `…Resumed`; `…Resumed` refreshes at once and restarts the timer | `AppVisibilityListener` in the page → Bloc |
| the app returns to foreground and something **app-wide** must react (re-check session, refresh config) | add an event to the global Bloc | **one** `AppLifecycleListener` in `lib/app/app.dart` |
| a permission may have changed in system settings | re-check the status on resume (and on `…Resumed`) | page → Bloc → permission port (data/core) |
| the user types into a form | persist the draft, debounced | Bloc → storage (`PreferencesStorage`) |
| the form opens (maybe after process death) | restore the draft | Bloc constructor / `…Started` |
| the form is submitted, or the user signs out | delete the draft | Bloc handler / sign-out cleanup |
| Android back / predictive back on an unsaved form | `PopScope(canPop: false)` + confirm dialog | page |

## Widget `State` essentials

- `build` runs **often** (theme, keyboard, parent rebuild). Never create
  controllers, Blocs, timers or listeners in `build`; never start work there.
  A `TextEditingController` created in `build` loses the text on the next
  rebuild — a classic "text vanished" bug.
- `initState`: create controllers and listeners, read a Bloc with
  `context.read` (no `dependOnInheritedWidgetOfExactType` here).
- `didChangeDependencies`: react to inherited data (`Theme`, `MediaQuery`,
  `TickerMode`). Runs after `initState` and every time those change.
- `didUpdateWidget(old)`: the parent rebuilt with new parameters (a new
  `orderId`) — compare `old.x != widget.x` and re-dispatch.
- `dispose`: dispose **everything** created in `initState`
  (`controller.dispose()`, `listener.dispose()`). Not a place to *save*:
  it is not called when the OS kills the process.
- After an `await` in a widget, check `context.mounted` (in `State`,
  `mounted`) before using `context` or `setState`.
- Screen-local state is still a Bloc (golden rule 2); a `StatefulWidget`
  only owns controllers, focus nodes and listeners.

## Route / screen: "open" is not "seen"

The page's Bloc is created in its `GoRoute` with `BlocProvider`, so it lives
exactly while the route is in the stack and **closes on pop**. But an open
page is often not seen:

- a page **pushed on top** keeps the one below alive;
- `StatefulShellRoute.indexedStack` (the home tabs) keeps **every visited
  tab alive** off screen;
- the app in **background** keeps everything alive.

`ModalRoute.isCurrentOf(context)` is the wrong signal: it stays `true` for a
page in a non-selected tab and under a page pushed on the root navigator.
`RouteAware` needs a `RouteObserver` per navigator and also misses tabs.
Use **`AppVisibilityListener`** (`lib/core/widgets/app_visibility_listener.dart`):
`visible` = app in foreground (resumed or inactive) **and**
`TickerMode` enabled (off under a pushed page, in an unselected tab, under a
root route). It fires only on a change, never on the first build — the
`…Started` from the route starts the work.

```dart
// order_tracking_page.dart (presentation)
AppVisibilityListener(
  onVisibilityChanged: (visible) => context.read<OrderTrackingBloc>().add(
    visible ? const OrderTrackingResumed() : const OrderTrackingPaused(),
  ),
  child: …,
)
```

```dart
// order_tracking_bloc.dart (application) — no Flutter lifecycle import
OrderTrackingBloc(this._getStatus, {this.interval = AppDurations.orderPolling}) // add the token
    : super(const OrderTrackingState.loading()) {
  on<OrderTrackingStarted>(_onActive);
  on<OrderTrackingResumed>(_onActive);            // refresh now + restart timer
  on<OrderTrackingPaused>((_, _) => _timer?.cancel());
  on<_OrderTrackingTicked>(_onTick, transformer: droppable());
}
@override
Future<void> close() { _timer?.cancel(); return super.close(); }
```

Guard `if (isClosed) return;` before starting the timer: a `…Started`
still queued when the page pops would otherwise schedule ticks on a closed
Bloc. The timer only `add`s a tick event; the interval is a named duration passed
to the constructor so tests shorten it. Transformers and timer rules:
`flutter-concurrency`. Emit rules: `flutter-bloc-state`.

## App / OS lifecycle

**States** (`AppLifecycleListener` callbacks in this order): going away
`inactive → hidden → paused` (`onInactive`, `onHide`, `onPause`); coming
back `paused → hidden → inactive → resumed` (`onRestart`, `onShow`,
`onResume`). `inactive` alone is a system dialog, the notification shade or
the iOS app switcher: the app is still seen. Prefer `AppLifecycleListener`
over a `WidgetsBindingObserver` mixin; `dispose()` it.

**App-wide reactions** go in **one** `AppLifecycleListener` owned by the
`App` widget (`lib/app/app.dart`, make it a `StatefulWidget`), which adds
events to global Blocs (`SessionBloc`, …). Features never listen for
app-wide concerns themselves, and never import `lib/app`.

**Process death.** In background Android may kill the process at any time
(low memory, the camera app, "Don't keep activities"). On return the app
cold-starts from the splash (the template sets no restoration ids, so the
user lands on the initial route, not the form); every Bloc, controller,
`state.extra` object and in-memory cache is gone; `dispose`, `close()` and
`detached` were never called.

- Anything the user would be angry to lose (a long form, a half-built
  order) is **persisted as it changes**: the Bloc saves a draft with
  `debounceRestartable(AppDurations.…)` (short, ~300–500 ms) through
  `PreferencesStorage` (sync `getString`, async `setString` / `remove`),
  via a small draft datasource, keyed in `StorageKeys`.
- **Flush on `…Paused`**: when `AppVisibilityListener` reports hidden, the
  Bloc writes the pending draft at once — the debounce window is exactly
  when the user switches apps. Saving again in `close()` is fine for a pop,
  but never the only save.
- Restore in the Bloc constructor or `…Started` (`getString` is sync, so the
  first state can already hold it); the page seeds its
  `TextEditingController` from that state in `initState`.
- Clear on successful submit and on sign-out (drafts are personal data).
- Secrets (passwords, card numbers, tokens) are never in a draft: go to
  `SecureStorage` or are simply re-typed.
- A route that needs data passes an **id in the path/query**, not an object
  in `state.extra`; the page reloads it by id.
- Larger offline data: `flutter-offline-first`.

**Permissions changed in system settings.** The user leaves to Settings,
grants (or revokes) and comes back: nothing tells the app except **resume**.
Wrap `permission_handler` behind an interface (a core port or the feature's
data source: `isGranted()`, `request()`, `openSettings()`), never in
`domain` or a Bloc import. The Bloc gets a `…PermissionChecked` event, added
on `…Started` and on every `…Resumed` (or from an `AppLifecycleListener(
onResume:)` in the page when nothing else listens). Native setup is part of the
change: `AndroidManifest.xml` `<uses-permission>`, the `Info.plist` usage
description (pt-BR) and, for `permission_handler` on iOS, the
`PERMISSION_<NAME>=1` macro in the `ios/Podfile` `post_install` — without
it iOS always reports denied. Permanently denied →
show a button that calls `openSettings()`; never loop `request()`. Revoking
a permission in iOS/Android settings may restart the process — the draft
rules above cover it.

**Back button.** Android back and predictive back pop the route; an
unsaved form wraps its body in `PopScope`:

```dart
PopScope(
  canPop: !state.hasUnsavedChanges,
  onPopInvokedWithResult: (didPop, _) async {
    if (didPop) return;
    final leave = await AppDialog.confirm(
      context,
      title: ComplaintStrings.leaveTitle, // strings, never literals
      message: ComplaintStrings.leaveMessage,
      confirmLabel: ComplaintStrings.leaveConfirm,
      destructive: true,
    );
    if (leave && context.mounted) context.pop();
  },
  child: …,
)
```

`canPop` must be known **before** the gesture (predictive back) — derive it
from state, never decide it inside the callback. `WillPopScope` is
deprecated.

## Testing

- **Bloc**: `blocTest` with a short `interval`; assert `…Paused` stops the
  ticks and `…Resumed` fetches at once. Permission: a fake port that flips
  from denied to granted between two `…Resumed`.
- **Process death**: build the Bloc, add changes, wait past the debounce,
  `close()` it, then build a **new** Bloc on the **same** in-memory
  `PreferencesStorage` fake and expect the draft in its first state. Also
  expect submit and sign-out to remove it.
- **Background / foreground in widget tests**: walk legal steps only;
  jumping `paused → resumed` throws "Invalid state transition".

```dart
void lifecycle(WidgetTester tester, List<AppLifecycleState> steps) {
  for (final step in steps) {
    tester.binding.handleAppLifecycleStateChanged(step);
  }
}
const toBackground = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
const toForeground = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];
```

- **Covered / other tab**: pump a `GoRouter` with the page, `push` another
  route or `go` to another `StatefulShellBranch`, `pumpAndSettle`, and
  verify the Bloc got `…Paused` (then `…Resumed` after `pop` / going back).
  `test/core/widgets/app_visibility_listener_test.dart` has all three setups.
- Never test with a real 10 s timer or `pumpAndSettle` while a periodic
  timer runs; pass a short interval or pause first (`flutter-testing-conventions`).

## Red flags

- `Timer.periodic` / `StreamSubscription` in a widget, or a Bloc that keeps
  polling in background or in a hidden tab.
- `ModalRoute.isCurrentOf`, `RouteAware` or `GoRouter` location checks to
  decide "is this screen seen".
- `WidgetsBinding.instance` / `AppLifecycleState` inside a Bloc or usecase.
- Saving **only** in `dispose`, `close()`, `deactivate` or on `detached`;
  trusting `state.extra` after a restart.
- A draft kept only behind a debounce, never flushed on `…Paused`.
- A draft that survives sign-out.
- A permission checked only once in `initState`.
- Several features each listening for resume to re-check the session.
- `PopScope` whose `canPop` is always `false`, or `WillPopScope`.

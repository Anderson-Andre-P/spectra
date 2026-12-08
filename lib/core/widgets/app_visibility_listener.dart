import 'package:material_ui/material_ui.dart';

/// Tells when [child] stops and starts being seen by the user.
///
/// Seen means both: the app is in the foreground (resumed, or inactive under
/// a system dialog) **and** this route is the one on screen — not covered by
/// a pushed page, not in a tab that is not selected. The second half comes
/// from [TickerMode], which the navigator and `StatefulShellRoute` turn off
/// for what they keep alive off screen; `ModalRoute.isCurrentOf` misses the
/// tab case and a page pushed on the root navigator.
///
/// [onVisibilityChanged] fires only on a change, never on the first build:
/// the page starts its work as it opens (its Bloc's `…Started` event) and
/// pauses / resumes it here. A typical use is a page polling while visible:
///
/// ```dart
/// AppVisibilityListener(
///   onVisibilityChanged: (visible) => context.read<OrderTrackingBloc>().add(
///     visible ? const OrderTrackingResumed() : const OrderTrackingPaused(),
///   ),
///   child: …,
/// )
/// ```
class AppVisibilityListener extends StatefulWidget {
  const AppVisibilityListener({
    super.key,
    required this.onVisibilityChanged,
    required this.child,
  });

  final ValueChanged<bool> onVisibilityChanged;
  final Widget child;

  @override
  State<AppVisibilityListener> createState() => _AppVisibilityListenerState();
}

class _AppVisibilityListenerState extends State<AppVisibilityListener> {
  late final AppLifecycleListener _lifecycle;
  bool _appInForeground = true;
  bool _routeOnScreen = true;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _appInForeground = _inForeground(WidgetsBinding.instance.lifecycleState);
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _appInForeground = _inForeground(state);
        _report();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeOnScreen = TickerMode.valuesOf(context).enabled;
    _report();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  static bool _inForeground(AppLifecycleState? state) => switch (state) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
  };

  void _report() {
    final visible = _appInForeground && _routeOnScreen;
    if (visible == _visible) return;
    _visible = visible;
    widget.onVisibilityChanged(visible);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

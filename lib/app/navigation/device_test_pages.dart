import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/device_tests/domain/entities/device_test.dart';
import 'app_routes.dart';

/// The screen of each device test, built for [AppRoutes.deviceTestPattern].
/// Each entry provides the blocs its page reads (its `TestSessionBloc`
/// included) and leaves through [leaveTest] and [closeTest]. A test missing
/// here is never opened: the route sends it to the list, like an
/// unavailable one.
final Map<DeviceTest, Widget Function(BuildContext context, DeviceTest test)>
deviceTestPages = {};

/// Opens [test] over the list. The list offers available tests only; a
/// test without a screen is not pushed, since a refused push would stack a
/// second list.
void openTest(BuildContext context, DeviceTest test) {
  if (!deviceTestPages.containsKey(test)) return;
  context.push(AppRoutes.deviceTest(test.slug));
}

/// Leaves a test after "Pular", "Próximo teste" or "Concluir": [next] (an
/// available test, see `TestsOverview.nextAvailable`) replaces the screen,
/// so back still returns to the list. Without a next test, or when it has
/// no screen yet, it goes back to the list.
void leaveTest(BuildContext context, DeviceTest? next) {
  if (next == null || !deviceTestPages.containsKey(next)) {
    closeTest(context);
  } else {
    context.pushReplacement(AppRoutes.deviceTest(next.slug));
  }
}

/// Back to the list without saving (close button, Android back). A test
/// opened from a link has no list below it, so the list is opened instead.
void closeTest(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.system);
  }
}

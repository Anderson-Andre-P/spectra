import 'dart:async';

import 'package:flutter_app_template/core/widgets/app_visibility_listener.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late List<bool> changes;

  setUp(() => changes = []);

  Widget watched() => AppVisibilityListener(
    onVisibilityChanged: changes.add,
    child: const Text('watched'),
  );

  /// Walks the lifecycle one legal step at a time: the framework asserts
  /// on a jump such as paused → resumed.
  void lifecycle(WidgetTester tester, List<AppLifecycleState> steps) {
    for (final step in steps) {
      tester.binding.handleAppLifecycleStateChanged(step);
    }
  }

  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  testWidgets('reports nothing while it stays visible', (tester) async {
    await tester.pumpWidget(MaterialApp(home: watched()));
    expect(changes, isEmpty);
  });

  testWidgets('hidden in the background, visible again on return', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: watched()));
    lifecycle(tester, toBackground);
    lifecycle(tester, toForeground);
    expect(changes, [false, true]);
  });

  testWidgets('inactive alone (a system dialog on top) still counts as seen', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: watched()));
    lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(changes, isEmpty);
  });

  testWidgets('hidden under a pushed page, visible again after the pop', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        GoRoute(
          path: '/a',
          builder: (_, _) => watched(),
          routes: [GoRoute(path: 'b', builder: (_, _) => const Text('b'))],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    unawaited(router.push<void>('/a/b'));
    await tester.pumpAndSettle();
    expect(changes, [false]);
    router.pop();
    await tester.pumpAndSettle();
    expect(changes, [false, true]);
  });

  testWidgets('hidden while its tab is not the selected one', (tester) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [GoRoute(path: '/a', builder: (_, _) => watched())],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/b', builder: (_, _) => const Text('b'))],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go('/b');
    await tester.pumpAndSettle();
    router.go('/a');
    await tester.pumpAndSettle();
    expect(changes, [false, true]);
  });

  testWidgets('a background trip while covered reports nothing extra', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        GoRoute(
          path: '/a',
          builder: (_, _) => watched(),
          routes: [GoRoute(path: 'b', builder: (_, _) => const Text('b'))],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    unawaited(router.push<void>('/a/b'));
    await tester.pumpAndSettle();
    lifecycle(tester, toBackground);
    lifecycle(tester, toForeground);
    expect(changes, [false]);
  });
}

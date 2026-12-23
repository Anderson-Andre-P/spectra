import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../application/multitouch_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/touch_capture.dart';
import '../widgets/visuals/device_visuals.dart';

/// The multitouch test (frame 40): a numbered circle under each finger on
/// the area, "3 toques" and "Mínimo 2 · este aparelho aceita até 10" under
/// it (the limit only when the phone reports one). Two fingers at once
/// pass it; "Falhou" fails it and "Repetir" starts over.
///
/// Reads the [TestSessionBloc] and [MultitouchBloc] above it.
class MultitouchTestPage extends StatelessWidget {
  const MultitouchTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The area that takes the fingers.
  static const areaKey = ValueKey('multitouch-test-area');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.multitouch;
    return MultiBlocListener(
      listeners: [
        BlocListener<MultitouchBloc, MultitouchState>(
          listenWhen: (previous, current) => !previous.passed && current.passed,
          listener: (context, _) => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.passed),
          ),
        ),
        // "Repetir" on the result runs the test again from nothing seen.
        BlocListener<TestSessionBloc, TestSessionState>(
          listenWhen: (previous, current) =>
              previous.phase == TestPhase.result &&
              current.phase == TestPhase.running,
          listener: (context, _) =>
              context.read<MultitouchBloc>().add(const MultitouchReset()),
        ),
      ],
      child: TestScaffold(
        test: test,
        fillBody: true,
        body: const _Area(),
        actions: TestActions.auto(
          failedLabel: s.failed,
          repeatLabel: s.retry,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onRepeat: () =>
              context.read<MultitouchBloc>().add(const MultitouchReset()),
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

/// The stage card of the test: the touch area with a numbered ring under
/// each finger, the count as the state and the limits as the instruction.
class _Area extends StatelessWidget {
  const _Area();

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    final bloc = context.read<MultitouchBloc>();
    final state = context.watch<MultitouchBloc>().state;
    final count = s.touches(state.pointers.length);
    return TestStageCard(
      title: count,
      instruction:
          '${s.instruction(DeviceTest.multitouch)} '
          '${s.multitouchLimits(MultitouchBloc.minPointers, state.maxTouchPoints)}',
      decorative: false,
      visual: Semantics(
        container: true,
        label: count,
        excludeSemantics: true,
        child: TouchCapture(
          child: Listener(
            key: MultitouchTestPage.areaKey,
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) =>
                bloc.add(PointerDown(e.pointer, e.localPosition)),
            onPointerMove: (e) =>
                bloc.add(PointerMoved(e.pointer, e.localPosition)),
            onPointerUp: (e) => bloc.add(PointerUp(e.pointer)),
            onPointerCancel: (e) => bloc.add(PointerUp(e.pointer)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.track,
                borderRadius: AppRadius.brLgPlus,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.brLgPlus,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final p in state.pointers.values)
                      Positioned(
                        left: p.dx - AppTestSizes.touchOuter / 2,
                        top: p.dy - AppTestSizes.touchOuter / 2,
                        child: const TouchDot(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../application/test_session_bloc.dart';
import '../../application/touch_grid_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/touch_capture.dart';

/// The touchscreen test (frame 39): a grid of 6 × 8 cells that turn green
/// as a finger crosses them, and "24 de 48 áreas tocadas" under it. The
/// test passes by itself when every cell is green; "Falhou" fails it and
/// "Repetir" clears the grid.
///
/// Reads the [TestSessionBloc] and [TouchGridBloc] above it.
class TouchscreenTestPage extends StatelessWidget {
  const TouchscreenTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  /// The grid, whose box takes the touches.
  static const gridKey = ValueKey('touchscreen-test-grid');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.touchscreen;
    return MultiBlocListener(
      listeners: [
        BlocListener<TouchGridBloc, TouchGridState>(
          listenWhen: (previous, current) =>
              !previous.complete && current.complete,
          listener: (context, _) => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.passed),
          ),
        ),
        // "Repetir" on the result runs the test again from a clear grid.
        BlocListener<TestSessionBloc, TestSessionState>(
          listenWhen: (previous, current) =>
              previous.phase == TestPhase.result &&
              current.phase == TestPhase.running,
          listener: (context, _) =>
              context.read<TouchGridBloc>().add(const TouchGridReset()),
        ),
      ],
      child: TestScaffold(
        test: test,
        instruction: s.instruction(test),
        fillLive: true,
        live: const _Grid(),
        actions: TestActions.auto(
          failedLabel: s.failed,
          repeatLabel: s.retry,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onRepeat: () =>
              context.read<TouchGridBloc>().add(const TouchGridReset()),
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }
}

/// The grid and its caption 16 below, centred together; the cells are 48
/// tall, the grid scaled down when the space is short.
class _Grid extends StatelessWidget {
  const _Grid();

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    final bloc = context.read<TouchGridBloc>();
    final state = context.watch<TouchGridBloc>().state;
    final progress = s.touchProgress(state.touched.length, state.total);
    final gap = AppSizes.testTouchGap;
    // The live area's width: the screen less its 24 margins.
    final area = Size(
      MediaQuery.sizeOf(context).width - 2 * AppSpacing.x2l,
      AppSizes.testTouchCell * bloc.rows + gap * (bloc.rows - 1),
    );
    void touch(PointerEvent e) =>
        bloc.add(TouchGridPointer(e.localPosition, area, pointer: e.pointer));
    void lift(PointerEvent e) =>
        bloc.add(TouchGridPointerUp(pointer: e.pointer));
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          // Laid out at the frame's size, then scaled down as one piece
          // when large text leaves less height (a LayoutBuilder cannot sit
          // in the scaffold's scrolling live area). The finger positions
          // are read in the unscaled grid, so the cells still match.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Semantics(
              container: true,
              label: progress,
              excludeSemantics: true,
              child: TouchCapture(
                child: Listener(
                  key: TouchscreenTestPage.gridKey,
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: touch,
                  onPointerMove: touch,
                  onPointerUp: lift,
                  onPointerCancel: lift,
                  child: SizedBox.fromSize(
                    size: area,
                    child: _Cells(
                      columns: bloc.columns,
                      rows: bloc.rows,
                      touched: state.touched,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        ExcludeSemantics(
          child: Text(
            progress,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: c.textMuted),
          ),
        ),
      ],
    );
  }
}

class _Cells extends StatelessWidget {
  const _Cells({
    required this.columns,
    required this.rows,
    required this.touched,
  });

  final int columns;
  final int rows;
  final Set<int> touched;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gap = AppSizes.testTouchGap;
    return Column(
      children: [
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) SizedBox(height: gap),
          SizedBox(
            height: AppSizes.testTouchCell,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < columns; column++) ...[
                  if (column > 0) SizedBox(width: gap),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: touched.contains(row * columns + column)
                            ? c.successSubtle
                            : c.card,
                        borderRadius: AppRadius.brBadge,
                        border: Border.all(
                          color: touched.contains(row * columns + column)
                              ? c.success
                              : c.border,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import 'test_header.dart';
import 'test_result_view.dart';

/// The frame every test screen shares (frames 38–54): the header with
/// close and "Pular", the [instruction], the [live] area padded 24 and
/// centred, and the [actions] bar. When the [TestSessionBloc] above it
/// shows a result, the result state replaces the live area and the bar,
/// and the line under the header reads "Resultado do teste".
///
/// It calls [onLeave] with the next available test (null: back to the
/// list) after "Pular", "Próximo teste" or "Concluir". The close button
/// and Android back call [onClose] and save nothing.
class TestScaffold extends StatelessWidget {
  const TestScaffold({
    super.key,
    required this.test,
    required this.instruction,
    required this.live,
    required this.actions,
    required this.onLeave,
    required this.onClose,
    required this.resultBody,
    this.fillLive = false,
  });

  /// The padded area [live] sits in.
  static const liveKey = ValueKey('test-scaffold-live');

  final DeviceTest test;
  final String instruction;
  final Widget live;

  /// The bottom of the running test, usually a `TestActions`.
  final Widget actions;
  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  /// The body of the result state for [TestRun].
  final String Function(TestRun run) resultBody;

  /// True when [live] fills the whole padded area (the touch grid, the
  /// colour panel). Otherwise it is centred and scrolls when large text
  /// makes it taller than the area.
  final bool fillLive;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: BlocListener<TestSessionBloc, TestSessionState>(
        listenWhen: (previous, current) =>
            previous.phase != TestPhase.left && current.phase == TestPhase.left,
        listener: (context, state) => onLeave(state.next),
        child: Scaffold(
          backgroundColor: c.screen,
          body: SafeArea(
            child: BlocBuilder<TestSessionBloc, TestSessionState>(
              builder: (context, state) {
                final run = state.phase == TestPhase.result ? state.run : null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TestHeader(
                      title: s.name(test),
                      closeLabel: s.close,
                      onClose: onClose,
                      skipLabel: s.skip,
                      onSkip: state.phase == TestPhase.running
                          ? () => context.read<TestSessionBloc>().add(
                              const TestSkipped(),
                            )
                          : null,
                    ),
                    if (run == null) ...[
                      Expanded(
                        child: _Running(
                          instruction: instruction,
                          live: live,
                          fillLive: fillLive,
                        ),
                      ),
                      actions,
                    ] else ...[
                      _Instruction(s.resultHeading),
                      Expanded(
                        child: _Result(
                          test: test,
                          run: run,
                          state: state,
                          body: resultBody(run),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The line under the header: what to do, or "Resultado do teste".
class _Instruction extends StatelessWidget {
  const _Instruction(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.x2l,
      AppSpacing.xs,
      AppSpacing.x2l,
      AppSpacing.sm,
    ),
    child: Text(
      text,
      style: AppTypography.body.copyWith(color: context.colors.textMuted),
    ),
  );
}

/// The instruction above the live area, padded 24. The live area takes the
/// rest of the height. When large text leaves too little room, both scroll:
/// a centred [live] gets its natural height, a filling one at least
/// [_fillMinShare] of the space.
class _Running extends StatelessWidget {
  const _Running({
    required this.instruction,
    required this.live,
    required this.fillLive,
  });

  /// The smallest part of the space between header and actions a filling
  /// live area keeps (the touch grid stays usable at large text).
  static const _fillMinShare = 0.5;

  final String instruction;
  final Widget live;
  final bool fillLive;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Instruction(instruction)),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            key: TestScaffold.liveKey,
            padding: EdgeInsets.all(AppSpacing.x2l),
            child: fillLive
                ? ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight * _fillMinShare,
                    ),
                    child: live,
                  )
                : Center(child: live),
          ),
        ),
      ],
    ),
  );
}

class _Result extends StatelessWidget {
  const _Result({
    required this.test,
    required this.run,
    required this.state,
    required this.body,
  });

  final DeviceTest test;
  final TestRun run;
  final TestSessionState state;
  final String body;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final summary = state.summary;
    final next = state.next;
    return TestResultView(
      passed: run.result == TestResult.passed,
      title: s.resultTitle(test, run.result),
      body: body,
      // The run just happened, so it is also "now" for the chip.
      meta: summary == null
          ? s.runDate(run.at, run.at)
          : s.testedChip(run.at, run.at, summary.tested, summary.available),
      repeatLabel: s.retry,
      onRepeat: () => context.read<TestSessionBloc>().add(const TestRepeated()),
      nextLabel: next == null ? s.finish : s.nextTest,
      // Through the session's one-time `left`, so a double tap leaves once.
      onNext: () =>
          context.read<TestSessionBloc>().add(const TestNextRequested()),
    );
  }
}

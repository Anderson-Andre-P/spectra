import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/common_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import 'test_header.dart';
import 'test_result_view.dart';

/// The frame every test screen shares: the header with the back button and
/// "Pular", then the [body] (the stage card, or a filling panel) with the
/// [actions] under it. When the [TestSessionBloc] above it shows a result,
/// the result state replaces both and the line under the header reads
/// "Resultado do teste".
///
/// By default [body] and [actions] scroll together, [AppSpacing.xl] from the
/// sides. With [fillBody] the body takes the height the pinned [actions]
/// leave (the touch grid, the colour panel).
///
/// It calls [onLeave] with the next available test (null: back to the
/// list) after "Pular", "Próximo teste" or "Concluir". The back button and
/// Android back call [onClose] and save nothing.
class TestScaffold extends StatelessWidget {
  const TestScaffold({
    super.key,
    required this.test,
    required this.body,
    required this.actions,
    required this.onLeave,
    required this.onClose,
    required this.resultBody,
    this.fillBody = false,
    this.title,
  });

  /// The padded area [body] sits in.
  static const bodyKey = ValueKey('test-scaffold-body');

  final DeviceTest test;
  final Widget body;

  /// The buttons under the running test, usually a `TestActions`.
  final Widget actions;
  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  /// The body of the result state for [TestRun].
  final String Function(TestRun run) resultBody;

  /// True when [body] fills the whole area (the touch grid, the colour
  /// panel) and [actions] stay pinned under it.
  final bool fillBody;

  /// The header's title when it is not the test's name (the volume screen
  /// serves two tests).
  final String? title;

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
                      title: title ?? s.name(test),
                      closeLabel: CommonStrings.of(context).back,
                      onClose: onClose,
                      skipLabel: s.skip,
                      onSkip: state.phase == TestPhase.running
                          ? () => context.read<TestSessionBloc>().add(
                              const TestSkipped(),
                            )
                          : null,
                    ),
                    if (run == null)
                      Expanded(
                        child: fillBody
                            ? _Filling(body: body, actions: actions)
                            : _Scrolling(body: body, actions: actions),
                      )
                    else ...[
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
      AppSpacing.xl,
      AppSpacing.xs,
      AppSpacing.xl,
      AppSpacing.sm,
    ),
    child: Text(
      text,
      style: AppTypography.body.copyWith(color: context.colors.textMuted),
    ),
  );
}

/// The body then the actions, [AppSpacing.lg] apart, scrolling together.
class _Scrolling extends StatelessWidget {
  const _Scrolling({required this.body, required this.actions});

  final Widget body;
  final Widget actions;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: TestScaffold.bodyKey,
    padding: EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.sm,
      AppSpacing.xl,
      AppSpacing.x2l,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        body,
        SizedBox(height: AppSpacing.md),
        actions,
      ],
    ),
  );
}

/// A body that takes the rest of the height, with the actions pinned below.
/// When large text leaves too little room, all of it scrolls and the body
/// keeps at least [_minShare] of the space.
class _Filling extends StatelessWidget {
  const _Filling({required this.body, required this.actions});

  /// The smallest part of the space a filling body keeps (the touch grid
  /// stays usable at large text).
  static const _minShare = 0.5;

  final Widget body;
  final Widget actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  key: TestScaffold.bodyKey,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight * _minShare,
                    ),
                    child: body,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.x2l,
                ),
                child: actions,
              ),
            ],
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

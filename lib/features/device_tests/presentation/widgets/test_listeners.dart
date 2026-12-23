import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/test_session_bloc.dart';
import '../../domain/entities/test_run.dart';

/// Wires an automatic test to its session (the [TestSessionBloc] above):
/// [finishWhen] turning true ends the test as passed, and "Repetir" on the
/// result (the session going from result back to running) calls [onRepeat].
class AutoTestListener<B extends StateStreamable<S>, S>
    extends StatelessWidget {
  const AutoTestListener({
    super.key,
    required this.finished,
    required this.onRepeat,
    required this.child,
  });

  /// True once the test passed by itself.
  final bool Function(S state) finished;
  final void Function(BuildContext context) onRepeat;
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<B, S>(
        listenWhen: (previous, current) =>
            !finished(previous) && finished(current),
        listener: (context, _) => context.read<TestSessionBloc>().add(
          const TestFinished(TestResult.passed),
        ),
      ),
      BlocListener<TestSessionBloc, TestSessionState>(
        listenWhen: (previous, current) =>
            previous.phase == TestPhase.result &&
            current.phase == TestPhase.running,
        listener: (context, _) => onRepeat(context),
      ),
    ],
    child: child,
  );
}

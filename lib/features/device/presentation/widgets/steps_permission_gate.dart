import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/permission_bloc.dart';
import '../../application/sensors_bloc.dart';
import 'permission_notice_listener.dart';

/// Asks for the activity permission over [child] when the phone has a step
/// counter, which Android 10+ only feeds once it is granted. [create] builds
/// the [PermissionBloc] (started by the caller); it is created only when the
/// sensor exists, so a phone without one is never asked. A grant restarts the
/// sensors' stream, so the count shows at once.
///
/// Reads the [SensorsBloc] above it.
class StepsPermissionGate extends StatelessWidget {
  const StepsPermissionGate({
    super.key,
    required this.create,
    required this.child,
  });

  /// The step counter's key in `SensorsInfo.available`.
  static const stepCounter = 'stepCounter';

  final PermissionBloc Function() create;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      BlocBuilder<SensorsBloc, SensorsState>(
        buildWhen: (a, b) => _has(a) != _has(b),
        builder: (context, state) => _has(state)
            ? BlocProvider<PermissionBloc>(
                create: (_) => create(),
                child: const _Asker(),
              )
            : const SizedBox.shrink(),
      ),
    ],
  );

  static bool _has(SensorsState s) =>
      s.info?.available.contains(stepCounter) ?? false;
}

class _Asker extends StatelessWidget {
  const _Asker();

  @override
  Widget build(BuildContext context) => PermissionNoticeListener(
    child: BlocListener<PermissionBloc, PermissionsState>(
      listenWhen: (_, b) => b.justGranted,
      listener: (context, _) => context.read<SensorsBloc>()
        ..add(const SensorsPaused())
        ..add(const SensorsResumed()),
      child: const SizedBox.shrink(),
    ),
  );
}

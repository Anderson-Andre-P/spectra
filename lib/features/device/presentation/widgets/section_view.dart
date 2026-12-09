import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/section_bloc.dart';
import '../device_strings.dart';

/// Shows a [SectionBloc]'s reading: a spinner first, the retry state when
/// the first read fails, then [builder] with the data and its history. Tells
/// the bloc when the screen stops and starts being seen, so polling pauses.
class SectionView<T> extends StatelessWidget {
  const SectionView({super.key, required this.builder});

  final Widget Function(BuildContext context, T data, List<double> history)
  builder;

  @override
  Widget build(BuildContext context) => AppVisibilityListener(
    onVisibilityChanged: (visible) => context.read<SectionBloc<T>>().add(
      visible ? const SectionResumed() : const SectionPaused(),
    ),
    child: BlocBuilder<SectionBloc<T>, SectionState<T>>(
      builder: (context, state) {
        final data = state.data;
        return switch (state.status) {
          SectionStatus.ready when data != null => builder(
            context,
            data,
            state.history,
          ),
          SectionStatus.failure => AppErrorView(
            title: DeviceStrings.errorTitle,
            message: state.failure?.message ?? DeviceStrings.noReading,
            retryLabel: DeviceStrings.retry,
            onRetry: () =>
                context.read<SectionBloc<T>>().add(const SectionStarted()),
          ),
          _ => const AppLoadingView(),
        };
      },
    ),
  );
}

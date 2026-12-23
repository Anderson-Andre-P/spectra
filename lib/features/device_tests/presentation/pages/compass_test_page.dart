import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/compass_bloc.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/motion_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/compass_visual.dart';

/// The compass test: a dial whose red needle keeps pointing north while the
/// phone turns, the heading as the title, the accuracy and the field
/// strength as chips and "Passou" / "Falhou". The person judges the needle.
///
/// Reads the [TestSessionBloc] and [CompassBloc] above it.
class CompassTestPage extends StatelessWidget {
  const CompassTestPage({
    super.key,
    required this.onLeave,
    required this.onClose,
  });

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.compass;
    final state = context.watch<CompassBloc>().state;
    final bloc = context.read<CompassBloc>();
    final reading = state.reading;
    final title = state.failed
        ? s.unavailableDetail
        : reading == null
        ? s.compassWaiting
        : s.compassHeading(
            _cardinal(s, reading.cardinal),
            reading.headingDeg.round() % 360,
          );
    return AppVisibilityListener(
      onVisibilityChanged: (visible) =>
          bloc.add(visible ? const CompassStarted() : const CompassPaused()),
      child: TestScaffold(
        test: test,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestStageCard(
              visual: CompassVisual(
                heading: reading?.headingDeg ?? 0,
                north: s.compassNorth,
                east: s.compassEast,
                south: s.compassSouth,
                west: s.compassWest,
                semanticsLabel: title,
              ),
              visualHeight: AppTestSizes.visualCompass,
              title: title,
              instruction: s.instruction(test),
            ),
            if (reading != null) ...[
              SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppChip(
                    label: s.compassAccuracy(reading.accuracy),
                    accent: switch (reading.accuracy) {
                      CompassAccuracy.high => AppAccent.emerald,
                      CompassAccuracy.medium => AppAccent.amber,
                      CompassAccuracy.low => AppAccent.red,
                    },
                  ),
                  AppChip(label: s.microtesla(reading.fieldUt)),
                ],
              ),
            ],
          ],
        ),
        actions: TestActions.confirm(
          question: s.question(test),
          failedLabel: s.failed,
          passedLabel: s.passed,
          onFailed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.failed),
          ),
          onPassed: () => context.read<TestSessionBloc>().add(
            const TestFinished(TestResult.passed),
          ),
        ),
        onLeave: onLeave,
        onClose: onClose,
        resultBody: (run) => s.resultBody(run.test, run.result),
      ),
    );
  }

  /// "NE" with the letters of the language. A point alone follows the dial
  /// (Leste is "L"); in a pair the east stays "E" (Nordeste) and the west
  /// follows the dial (Noroeste is "NO").
  static String _cardinal(DeviceTestsStrings s, String cardinal) {
    if (cardinal.length == 1) {
      return switch (cardinal) {
        'N' => s.compassNorth,
        'E' => s.compassEast,
        'S' => s.compassSouth,
        _ => s.compassWest,
      };
    }
    final first = cardinal.startsWith('N') ? s.compassNorth : s.compassSouth;
    final second = cardinal.endsWith('E') ? 'E' : s.compassWest;
    return '$first$second';
  }
}

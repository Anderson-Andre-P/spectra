import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/gps_bloc.dart';
import '../../application/signal_access.dart';
import '../../application/test_session_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/signal_readings.dart';
import '../../domain/entities/test_run.dart';
import '../device_tests_strings.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_scaffold.dart';
import '../widgets/test_signal_widgets.dart';
import '../widgets/test_stage_card.dart';
import '../widgets/visuals/radar_visual.dart';

/// The GPS test: a green radar with one blip per visible satellite, the
/// position, its accuracy and the satellites in use as chips, "Reiniciar
/// busca" and "Passou" / "Falhou". The location permission is asked with the
/// app's own dialog first.
///
/// Each blip sits where its satellite is in the sky (azimuth round the
/// radar, elevation from the rim at the horizon to the centre overhead). A
/// phone that reports only counts gets blips spread evenly: their number is
/// real, their place is not.
///
/// Reads the [TestSessionBloc] and [GpsBloc] above it.
class GpsTestPage extends StatelessWidget {
  const GpsTestPage({super.key, required this.onLeave, required this.onClose});

  /// The button that restarts the search, or asks for the permission.
  static const restartKey = ValueKey('gps-restart');

  final void Function(DeviceTest? next) onLeave;
  final VoidCallback onClose;

  /// One blip per satellite of [reading], at its place in the sky; the
  /// counts alone give [spreadDots].
  static List<RadarDot> dotsOf(GpsReading? reading) {
    final sats = reading?.satellites ?? const <GpsSatellite>[];
    if (sats.isEmpty) {
      return spreadDots(
        reading?.satellitesVisible ?? 0,
        reading?.satellitesUsed ?? 0,
      );
    }
    return [
      for (final sat in sats)
        RadarDot(
          angle: sat.azimuthDeg,
          // 0 on the horizon (the rim), 90 overhead (the centre).
          radius: 1 - (sat.elevationDeg / 90).clamp(0.0, 1.0),
          used: sat.used,
        ),
    ];
  }

  /// [count] blips spread over the rings; the first [used] are lit.
  static List<RadarDot> spreadDots(int count, int used) => [
    for (var i = 0; i < count; i++)
      RadarDot(
        // The golden angle spreads the blips without lining them up.
        angle: (i * 137.5) % 360,
        radius: 0.4 + ((i * 7) % 5) * 0.12,
        used: i < used,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    const test = DeviceTest.gps;
    final state = context.watch<GpsBloc>().state;
    final bloc = context.read<GpsBloc>();
    final reading = state.reading;
    final visible = reading?.satellitesVisible;
    final used = reading?.satellitesUsed;
    final needsPermission = signalNeedsPermission(state.access);
    void ask(SignalAccess access) => askSignalPermission(
      context,
      access: access,
      kind: SignalPermissionKind.location,
      onAllowed: () => bloc.add(const GpsPermissionAllowed()),
      onSettings: () => bloc.add(const GpsSettingsRequested()),
    );
    final title = switch (state.access) {
      SignalAccess.denied || SignalAccess.blocked => s.permissionNeededTitle,
      SignalAccess.unavailable => s.unavailableDetail,
      SignalAccess.checking => s.gpsSearching,
      SignalAccess.granted =>
        state.failed && !state.passed
            ? s.gpsFailed
            : state.passed
            ? (visible == null ? s.gpsFixedNoCount : s.gpsFixed(visible))
            : visible == null || visible == 0
            ? s.gpsSearching
            : '${s.gpsSearching} ${s.gpsSatellites(visible)}',
    };
    final latitude = reading?.latitude;
    final longitude = reading?.longitude;
    final accuracy = reading?.accuracyM;
    return AppVisibilityListener(
      onVisibilityChanged: (visible) =>
          bloc.add(visible ? const GpsStarted() : const GpsPaused()),
      child: BlocListener<GpsBloc, GpsState>(
        listenWhen: (previous, current) =>
            previous.access != SignalAccess.denied &&
            current.access == SignalAccess.denied,
        listener: (context, state) => ask(state.access),
        child: TestScaffold(
          test: test,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TestStageCard(
                visual: RadarVisual(
                  dots: dotsOf(reading),
                  semanticsLabel: title,
                ),
                visualHeight: AppTestSizes.visualGps,
                title: title,
                instruction: state.access == SignalAccess.blocked
                    ? s.permissionBlockedBody
                    : s.instruction(test),
              ),
              if (state.passed) ...[
                SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    if (latitude != null && longitude != null)
                      AppChip(
                        label:
                            '${s.coordinate(latitude)}, '
                            '${s.coordinate(longitude)}',
                      ),
                    if (accuracy != null)
                      AppChip(
                        label: '± ${accuracy.round()} m',
                        accent: AppAccent.emerald,
                      ),
                    // A fix needs satellites: "0 in use" next to a position
                    // is a phone that does not flag them, not a number.
                    if (used != null && used > 0)
                      AppChip(label: s.gpsSatellitesUsed(used)),
                  ],
                ),
              ],
            ],
          ),
          actions: TestActions.confirm(
            lead: needsPermission
                ? signalPermissionButton(
                    context,
                    key: restartKey,
                    access: state.access,
                    kind: SignalPermissionKind.location,
                    onAllowed: () => bloc.add(const GpsPermissionAllowed()),
                    onSettings: () => bloc.add(const GpsSettingsRequested()),
                  )
                : TestActionButton(
                    key: restartKey,
                    label: s.gpsRestart,
                    style: TestActionStyle.primary,
                    onPressed: state.access == SignalAccess.granted
                        ? () => bloc.add(const GpsStarted())
                        : null,
                  ),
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
      ),
    );
  }
}

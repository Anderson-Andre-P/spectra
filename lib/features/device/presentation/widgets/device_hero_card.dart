import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_ring_gauge.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';
import '../device_strings.dart';

/// One progress ring under the phone's name: a [label] ("CPU") below a
/// ring filled to [value] (0 to 1), with [reading] ("37%") in the middle.
/// A `null` [value] draws the empty ring.
class DeviceHeroGauge {
  const DeviceHeroGauge({
    required this.label,
    required this.reading,
    required this.value,
    required this.accent,
  });

  final String label;
  final String reading;
  final double? value;
  final AppAccent accent;
}

/// The phone at a glance: "SEU APARELHO", its name and the line that
/// identifies it on the blue gradient, a status pill, and under them a row
/// of progress rings (CPU, RAM, battery).
class DeviceHeroCard extends StatelessWidget {
  const DeviceHeroCard({
    super.key,
    required this.name,
    required this.details,
    this.status,
    this.statusTone = AppTone.neutral,
    this.gauges = const [],
  });

  final String name;
  final String details;

  /// The phone's state in a word ("Normal"); no pill when `null`.
  final String? status;
  final AppTone statusTone;
  final List<DeviceHeroGauge> gauges;

  /// The name and the details are white at 92%; the label stays solid.
  static const _textAlpha = .92;

  static const gradientKey = ValueKey('device-hero-gradient');
  static const statusKey = ValueKey('device-hero-status');

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    final soft = c.onPrimary.withValues(alpha: _textAlpha);
    final gap = SizedBox(height: AppSpacing.xsPlus);
    final status = this.status;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brX3l,
          border: Border.all(color: c.border),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.brX3l,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                key: gradientKey,
                decoration: BoxDecoration(gradient: AppHeroTone.blue.gradient),
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lgPlus),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.yourDevice.toUpperCase(),
                              style: AppTypography.heroLabel.copyWith(
                                color: c.onPrimary,
                              ),
                            ),
                          ),
                          if (status != null)
                            AppStatusPill(
                              key: statusKey,
                              label: status,
                              tone: statusTone,
                            ),
                        ],
                      ),
                      gap,
                      Text(
                        name,
                        style: AppTypography.heroModel.copyWith(color: soft),
                      ),
                      gap,
                      Text(
                        details,
                        style: AppTypography.homeLine.copyWith(color: soft),
                      ),
                    ],
                  ),
                ),
              ),
              if (gauges.isNotEmpty)
                ColoredBox(
                  color: c.card,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        for (final g in gauges) Expanded(child: _Gauge(g)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Gauge extends StatelessWidget {
  const _Gauge(this.gauge);

  final DeviceHeroGauge gauge;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppRingGauge(
        value: gauge.value,
        label: gauge.reading,
        accent: gauge.accent,
        size: AppSizes.heroGauge,
        strokeWidth: AppSizes.heroGaugeStroke,
      ),
      SizedBox(height: AppSpacing.xs),
      // A label wider than its third of the card shrinks to fit.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          gauge.label.toUpperCase(),
          maxLines: 1,
          style: AppTypography.tileLabel.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ),
    ],
  );
}

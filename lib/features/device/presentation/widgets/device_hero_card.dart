import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_ring_gauge.dart';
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
/// identifies it, a status pill, and under them a row of progress rings
/// (CPU, RAM, battery), all on the blue gradient.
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

  static const gradientKey = ValueKey('device-hero-gradient');
  static const statusKey = ValueKey('device-hero-status');

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final status = this.status;
    return MergeSemantics(
      child: DecoratedBox(
        key: gradientKey,
        decoration: BoxDecoration(
          gradient: AppHeroTone.blue.gradient,
          borderRadius: AppRadius.brX3l,
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      s.yourDevice.toUpperCase(),
                      style: AppTypography.heroLabel.copyWith(
                        color: AppHeroInk.muted,
                      ),
                    ),
                  ),
                  if (status != null)
                    DeviceHeroPill(
                      key: statusKey,
                      label: status,
                      tone: statusTone,
                    ),
                ],
              ),
              Text(
                name,
                style: AppTypography.heroModel.copyWith(
                  color: AppHeroInk.strong,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                details,
                style: AppTypography.homeLine.copyWith(
                  color: AppHeroInk.detail,
                ),
              ),
              if (gauges.isNotEmpty) ...[
                SizedBox(height: AppSpacing.x2l),
                Row(
                  children: [
                    for (final g in gauges) Expanded(child: _Gauge(g)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The state pill: white at 20% with a dot in the state's colour.
class DeviceHeroPill extends StatelessWidget {
  const DeviceHeroPill({super.key, required this.label, required this.tone});

  final String label;
  final AppTone tone;

  Color get _dot => switch (tone) {
    AppTone.success => AppHeroInk.live,
    AppTone.alert => AppHeroInk.ringAmber,
    AppTone.danger => AppHeroInk.ringRed,
    _ => AppHeroInk.strong,
  };

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppHeroInk.ringTrack,
      borderRadius: AppRadius.brFull,
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: AppSizes.chipHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: _dot, shape: BoxShape.circle),
              child: SizedBox.square(dimension: AppSizes.liveDot),
            ),
            SizedBox(width: AppSpacing.xsPlus),
            Text(
              label,
              maxLines: 1,
              style: AppTypography.pill.copyWith(color: AppHeroInk.strong),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Gauge extends StatelessWidget {
  const _Gauge(this.gauge);

  final DeviceHeroGauge gauge;

  /// The light arc of the ring on the gradient.
  Color get _arc => switch (gauge.accent) {
    AppAccent.violet ||
    AppAccent.indigo ||
    AppAccent.blue => AppHeroInk.ringBlue,
    AppAccent.green ||
    AppAccent.emerald ||
    AppAccent.sky => AppHeroInk.ringMint,
    AppAccent.red => AppHeroInk.ringRed,
    _ => AppHeroInk.ringAmber,
  };

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppRingGauge(
        value: gauge.value,
        label: gauge.reading,
        color: _arc,
        trackColor: AppHeroInk.ringTrack,
        labelColor: AppHeroInk.strong,
        size: AppSizes.heroGauge,
        strokeWidth: AppSizes.heroGaugeStroke,
      ),
      SizedBox(height: AppSpacing.smPlus),
      // A label wider than its third of the card shrinks to fit.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          gauge.label.toUpperCase(),
          maxLines: 1,
          style: AppTypography.ringLabel.copyWith(color: AppHeroInk.detail),
        ),
      ),
    ],
  );
}

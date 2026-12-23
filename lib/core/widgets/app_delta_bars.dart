import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Vertical bars around a centre line: a reading above zero rises from the
/// line in [positive], one below zero hangs from it in [negative] (battery
/// current: charge and discharge). The tallest bar fills its half of the
/// plot, or [maxAbs] when given (a plot never scales below [minScale]); a `null` slot is left empty and a bar is
/// never thinner than a sliver, so a small reading still shows. A screen
/// reader hears [semanticLabel] only. Three hairlines run across the plot,
/// the middle one on the centre line, and a bar is as wide as
/// [AppSizes.deltaBar] unless its slot is narrower.
class AppDeltaBars extends StatelessWidget {
  const AppDeltaBars({
    super.key,
    required this.values,
    this.positive = AppAccent.green,
    this.negative = AppAccent.amber,
    this.maxAbs,
    this.minScale = 0,
    this.height,
    this.semanticLabel,
  });

  final List<double?> values;
  final AppAccent positive;
  final AppAccent negative;
  final double? maxAbs;

  /// The smallest value the full half stands for, so a quiet phone does not
  /// fill the plot with its noise.
  final double minScale;
  final double? height;
  final String? semanticLabel;

  static const positiveKey = ValueKey('app-delta-bars-positive');
  static const negativeKey = ValueKey('app-delta-bars-negative');
  static const centerKey = ValueKey('app-delta-bars-center');

  /// The smallest share of a half a drawn bar takes.
  static const minShare = 0.04;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final finite = [
      for (final v in values)
        if (v != null && v.isFinite) v.abs(),
    ];
    final scale = math.max(
      minScale,
      maxAbs ?? (finite.isEmpty ? 0.0 : finite.reduce((a, b) => a > b ? a : b)),
    );
    double share(double v) =>
        scale <= 0 ? minShare : (v.abs() / scale).clamp(minShare, 1).toDouble();
    Widget half(double? v, {required bool up}) {
      final drawn = v != null && v.isFinite && (up ? v >= 0 : v < 0);
      return Expanded(
        child: Align(
          alignment: up ? Alignment.bottomCenter : Alignment.topCenter,
          child: drawn
              ? ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: AppSizes.deltaBar),
                  child: FractionallySizedBox(
                    heightFactor: share(v),
                    widthFactor: 1,
                    child: DecoratedBox(
                      key: up ? positiveKey : negativeKey,
                      decoration: BoxDecoration(
                        color: c.accent(up ? positive : negative),
                        borderRadius: AppRadius.brBar,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      );
    }

    Widget line({Key? key}) => SizedBox(
      key: key,
      height: AppSizes.hairline,
      width: double.infinity,
      child: ColoredBox(color: c.border),
    );

    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: height ?? AppSizes.chartTall,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  SizedBox(height: AppSpacing.xsPlus),
                  line(),
                  const Spacer(),
                  line(key: centerKey),
                  const Spacer(),
                  line(),
                  SizedBox(height: AppSpacing.xsPlus),
                ],
              ),
            ),
            Row(
              children: [
                for (final (i, v) in values.indexed) ...[
                  if (i > 0) SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Column(
                      children: [half(v, up: true), half(v, up: false)],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

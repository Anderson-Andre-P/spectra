import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Vertical bars around a centre line: a reading above zero rises from the
/// line in [positive], one below zero hangs from it in [negative] (battery
/// current: charge and discharge). The tallest bar fills its half of the
/// plot, or [maxAbs] when given; a `null` slot is left empty and a bar is
/// never thinner than a sliver, so a small reading still shows. A screen
/// reader hears [semanticLabel] only.
class AppDeltaBars extends StatelessWidget {
  const AppDeltaBars({
    super.key,
    required this.values,
    this.positive = AppAccent.green,
    this.negative = AppAccent.amber,
    this.maxAbs,
    this.height,
    this.semanticLabel,
  });

  final List<double?> values;
  final AppAccent positive;
  final AppAccent negative;
  final double? maxAbs;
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
    final scale =
        maxAbs ??
        (finite.isEmpty ? 0.0 : finite.reduce((a, b) => a > b ? a : b));
    double share(double v) =>
        scale <= 0 ? minShare : (v.abs() / scale).clamp(minShare, 1).toDouble();
    Widget half(double? v, {required bool up}) {
      final drawn = v != null && v.isFinite && (up ? v >= 0 : v < 0);
      return Expanded(
        child: Align(
          alignment: up ? Alignment.bottomCenter : Alignment.topCenter,
          child: drawn
              ? FractionallySizedBox(
                  heightFactor: share(v),
                  widthFactor: 1,
                  child: DecoratedBox(
                    key: up ? positiveKey : negativeKey,
                    decoration: BoxDecoration(
                      color: c.accent(up ? positive : negative),
                      borderRadius: AppRadius.brBadge,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: height ?? AppSizes.chartTall,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Center(
                child: SizedBox(
                  key: centerKey,
                  height: AppSizes.hairline,
                  width: double.infinity,
                  child: ColoredBox(color: c.divider),
                ),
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

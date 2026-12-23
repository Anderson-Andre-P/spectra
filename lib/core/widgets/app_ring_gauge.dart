import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Ring that fills clockwise from the top to [value] (0 to 1, clamped) on
/// the track colour, with a [label] (the reading) in the middle and an
/// optional [caption] under it. A `null` [value] draws the empty track
/// (no reading). A screen reader hears [semanticLabel] only.
class AppRingGauge extends StatelessWidget {
  const AppRingGauge({
    super.key,
    required this.value,
    this.label,
    this.caption,
    this.accent,
    this.size,
    this.strokeWidth,
    this.semanticLabel,
    this.color,
    this.trackColor,
    this.labelColor,
    this.roundCap = true,
  });

  final double? value;

  /// Centre text; `null` leaves the middle empty.
  final String? label;
  final String? caption;

  /// Colour of the arc; defaults to `primary`.
  final AppAccent? accent;
  final double? size;
  final double? strokeWidth;
  final String? semanticLabel;

  /// Colours for a ring on a coloured surface (the Home's gradient): the
  /// arc, the track and the reading. They replace the accent and the
  /// theme's.
  final Color? color;
  final Color? trackColor;
  final Color? labelColor;

  /// Whether the arc ends in a round cap (the default) or a flat cut.
  final bool roundCap;

  static const paintKey = ValueKey('app-ring-gauge-paint');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = this.accent;
    final color = this.color ?? (accent == null ? c.primary : c.accent(accent));
    final dimension = size ?? AppSizes.ringGauge;
    final stroke = strokeWidth ?? AppSizes.ringGaugeStroke;
    final label = this.label;
    final caption = this.caption;
    final target = value?.clamp(0, 1).toDouble() ?? 0;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(
        dimension: dimension,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: AppDurations.gauge,
          curve: Curves.easeOutCubic,
          builder: (context, fraction, _) => CustomPaint(
            key: paintKey,
            painter: RingGaugePainter(
              fraction: fraction,
              color: color,
              track: trackColor ?? c.track,
              strokeWidth: stroke,
              roundCap: roundCap,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(stroke + AppSpacing.xxs),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (label != null)
                        Text(
                          label,
                          maxLines: 1,
                          style: AppTypography.gaugeValue.copyWith(
                            color: labelColor ?? c.textPrimary,
                          ),
                        ),
                      if (caption != null)
                        Text(
                          caption,
                          maxLines: 1,
                          style: AppTypography.chartMicro.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the track and the arc of an [AppRingGauge].
class RingGaugePainter extends CustomPainter {
  const RingGaugePainter({
    required this.fraction,
    required this.color,
    required this.track,
    required this.strokeWidth,
    this.roundCap = true,
  });

  final double fraction;
  final Color color;
  final Color track;
  final double strokeWidth;
  final bool roundCap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = roundCap ? StrokeCap.round : StrokeCap.butt;
    canvas.drawArc(arc, 0, 2 * math.pi, false, paint..color = track);
    if (fraction > 0) {
      canvas.drawArc(
        arc,
        -math.pi / 2,
        2 * math.pi * fraction,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(RingGaugePainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.track != track ||
      old.strokeWidth != strokeWidth ||
      old.roundCap != roundCap;
}

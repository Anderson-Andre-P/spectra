import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_accents.dart';
import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// One blip of a [RadarVisual]: a satellite, a Bluetooth device.
@immutable
class RadarDot {
  const RadarDot({required this.angle, required this.radius, this.used = true});

  /// Degrees clockwise from the top (an azimuth).
  final double angle;

  /// Distance from the centre, 0 (centre) to 1 (outer ring).
  final double radius;

  /// A dot that is not [used] (a satellite not in the fix) is drawn faint.
  final bool used;
}

/// Radar of the GPS and Bluetooth tests: three rings, a centre dot and one
/// blip per [dots] entry, in the [accent] hue.
class RadarVisual extends StatelessWidget {
  const RadarVisual({
    super.key,
    required this.dots,
    required this.semanticsLabel,
    this.accent = AppAccent.emerald,
  });

  final List<RadarDot> dots;
  final String semanticsLabel;
  final AppAccent accent;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.accent(accent);
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppStageSizes.radar,
        child: CustomPaint(
          painter: RadarPainter(color: color, dots: dots),
        ),
      ),
    );
  }
}

/// Paints [RadarVisual] on a 200 x 200 canvas scaled to the widget.
class RadarPainter extends CustomPainter {
  const RadarPainter({required this.color, required this.dots});

  final Color color;
  final List<RadarDot> dots;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / AppStageSizes.designSquare);
    const centre = Offset(100, 100);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Rings (diameters 200, 140, 80) fade towards the outside; the stroke
    // sits inside the circle.
    for (final (d, alpha) in const [(200.0, .2), (140.0, .267), (80.0, .4)]) {
      canvas.drawCircle(
        centre,
        d / 2 - 1,
        ring..color = color.withValues(alpha: alpha),
      );
    }
    canvas.drawCircle(centre, 4, Paint()..color = color);
    for (final dot in dots) {
      final t = dot.angle * math.pi / 180;
      final r = dot.radius.clamp(0.0, 1.0) * 100;
      canvas.drawCircle(
        centre + Offset(r * math.sin(t), -r * math.cos(t)),
        5,
        Paint()..color = color.withValues(alpha: dot.used ? .8 : .33),
      );
    }
  }

  @override
  bool shouldRepaint(RadarPainter old) =>
      old.color != color || old.dots != dots;
}

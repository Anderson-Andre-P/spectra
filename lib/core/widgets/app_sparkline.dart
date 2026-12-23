import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Tiny line of [points] (oldest first) without axes, for the corner of a
/// tile. The scale follows the data unless [minY] / [maxY] are given. A
/// `null` (or non-finite) point breaks the line. A screen reader hears
/// [semanticLabel] only.
class AppSparkline extends StatelessWidget {
  const AppSparkline({
    super.key,
    required this.points,
    this.accent,
    this.minY,
    this.maxY,
    this.width,
    this.height,
    this.curved = false,
    this.semanticLabel,
  });

  final List<double?> points;
  final AppAccent? accent;
  final double? minY;
  final double? maxY;
  final double? width;
  final double? height;

  /// Joins the points with a smooth curve instead of straight segments.
  final bool curved;
  final String? semanticLabel;

  static const paintKey = ValueKey('app-sparkline-paint');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = this.accent;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        width: width ?? AppSizes.sparklineWidth,
        height: height ?? AppSizes.sparkline,
        child: CustomPaint(
          key: paintKey,
          painter: SparklinePainter(
            points: points,
            color: accent == null ? c.primary : c.accent(accent),
            minY: minY,
            maxY: maxY,
            strokeWidth: AppSizes.chartLine,
            curved: curved,
          ),
        ),
      ),
    );
  }
}

/// Paints an [AppSparkline].
class SparklinePainter extends CustomPainter {
  const SparklinePainter({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.minY,
    this.maxY,
    this.curved = false,
  });

  final List<double?> points;
  final Color color;
  final double strokeWidth;
  final bool curved;
  final double? minY;
  final double? maxY;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [
      for (final p in points)
        if (p != null && p.isFinite) p,
    ];
    if (values.isEmpty) return;
    var lo = minY ?? values.reduce((a, b) => a < b ? a : b);
    var hi = maxY ?? values.reduce((a, b) => a > b ? a : b);
    if (hi <= lo) {
      lo -= 1;
      hi += 1;
    }
    // A span of nothing or past the double range (a sensor's sentinel value
    // such as `3.4e38`) has no scale: the line runs through the middle.
    final span = hi - lo;
    final scaled = span > 0 && span.isFinite;
    final inset = strokeWidth;
    final step = points.length > 1 ? size.width / (points.length - 1) : 0.0;
    Offset at(int i, double y) => Offset(
      i * step,
      inset +
          (size.height - 2 * inset) * (1 - (scaled ? (y - lo) / span : 0.5)),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    var pen = false;
    var last = Offset.zero;
    for (final (i, p) in points.indexed) {
      if (p == null || !p.isFinite) {
        pen = false;
        continue;
      }
      final o = at(i, p);
      if (pen) {
        if (curved) {
          final mid = (last.dx + o.dx) / 2;
          path.cubicTo(mid, last.dy, mid, o.dy, o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
        last = o;
      } else {
        // Each run starts with a dot, so a lone reading is still seen.
        path.moveTo(o.dx, o.dy);
        canvas.drawCircle(o, strokeWidth / 2, Paint()..color = color);
        pen = true;
        last = o;
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SparklinePainter old) =>
      old.points != points ||
      old.color != color ||
      old.minY != minY ||
      old.maxY != maxY ||
      old.curved != curved ||
      old.strokeWidth != strokeWidth;
}

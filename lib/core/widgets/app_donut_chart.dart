import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';
import 'app_segment_bar.dart';

export 'app_segment_bar.dart' show AppSegment;

/// Donut split into [segments] with a small gap between slices, and a
/// [center] widget (the total, a label). When [total] is given and larger
/// than the sum, the rest is the track. A screen reader hears
/// [semanticLabel] only.
class AppDonutChart extends StatelessWidget {
  const AppDonutChart({
    super.key,
    required this.segments,
    this.total,
    this.center,
    this.size,
    this.strokeWidth,
    this.semanticLabel,
  });

  final List<AppSegment> segments;
  final double? total;
  final Widget? center;
  final double? size;
  final double? strokeWidth;
  final String? semanticLabel;

  static const paintKey = ValueKey('app-donut-chart-paint');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dimension = size ?? AppSizes.donut;
    final stroke = strokeWidth ?? AppSizes.donutStroke;
    final drawn = [
      for (final s in segments)
        if (s.value > 0 && s.value.isFinite) s,
    ];
    final shares = AppSegmentBar.shares(segments, total);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(
        dimension: dimension,
        child: CustomPaint(
          key: paintKey,
          painter: DonutPainter(
            shares: shares.sublist(0, drawn.length),
            colors: [for (final s in drawn) c.accent(s.accent)],
            hasRest: shares.last > 0,
            rest: shares.last,
            track: c.track,
            strokeWidth: stroke,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(stroke + AppSpacing.xs),
              child: FittedBox(fit: BoxFit.scaleDown, child: center),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the slices of an [AppDonutChart]; [shares] sum to at most 1.
class DonutPainter extends CustomPainter {
  const DonutPainter({
    required this.shares,
    required this.colors,
    required this.hasRest,
    required this.rest,
    required this.track,
    required this.strokeWidth,
  });

  final List<double> shares;
  final List<Color> colors;
  final bool hasRest;
  final double rest;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final arc = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final pieces = shares.length + (hasRest ? 1 : 0);
    if (pieces == 0) {
      canvas.drawArc(arc, 0, 2 * math.pi, false, paint..color = track);
      return;
    }
    final gap = pieces > 1 ? AppSizes.donutGapDegrees * math.pi / 180 : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < pieces; i++) {
      final share = i < shares.length ? shares[i] : rest;
      final sweep = math.max(0.0, 2 * math.pi * share - gap);
      paint.color = i < shares.length ? colors[i] : track;
      canvas.drawArc(arc, start + gap / 2, sweep, false, paint);
      start += 2 * math.pi * share;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) =>
      old.shares != shares ||
      old.colors != colors ||
      old.rest != rest ||
      old.track != track ||
      old.strokeWidth != strokeWidth;
}

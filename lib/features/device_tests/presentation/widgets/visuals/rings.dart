import 'package:material_ui/material_ui.dart';

/// One circle of a [RingsVisual], centred on the others.
@immutable
class RingSpec {
  const RingSpec.fill(this.diameter, this.color) : strokeWidth = null;
  const RingSpec.stroke(this.diameter, this.color, this.strokeWidth);

  final double diameter;
  final Color color;

  /// `null` fills the circle.
  final double? strokeWidth;
}

/// Concentric circles, the base of the glow, pulse, fingerprint and
/// proximity visuals. Drawn outside in, so the [rings] list runs from the
/// widest to the smallest.
class RingsVisual extends StatelessWidget {
  const RingsVisual({
    super.key,
    required this.rings,
    required this.side,
    this.child,
  });

  final List<RingSpec> rings;

  /// The square the circles are centred in.
  final double side;

  /// Drawn over the circles, centred.
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: side,
    child: CustomPaint(
      painter: _RingsPainter(rings),
      child: Center(child: child),
    ),
  );
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.rings);

  final List<RingSpec> rings;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final ring in rings) {
      final stroke = ring.strokeWidth;
      final paint = Paint()
        ..color = ring.color
        ..isAntiAlias = true;
      if (stroke == null) {
        canvas.drawCircle(center, ring.diameter / 2, paint);
      } else {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke;
        canvas.drawCircle(center, ring.diameter / 2 - stroke / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.rings != rings;
}

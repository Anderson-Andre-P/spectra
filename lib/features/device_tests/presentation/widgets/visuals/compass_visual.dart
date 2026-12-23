import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Stage of the compass test: a dial with 36 ticks (a long one every 90
/// degrees), N / E / S / W, a red north needle and a slate south needle.
///
/// [heading] is where the top of the phone points, in degrees clockwise
/// from north; the needles turn the opposite way so the red one keeps
/// pointing at north. The letters stay upright. The four letters are passed
/// in so they follow the language.
class CompassVisual extends StatelessWidget {
  const CompassVisual({
    super.key,
    required this.heading,
    required this.north,
    required this.east,
    required this.south,
    required this.west,
    required this.semanticsLabel,
  });

  final double heading;
  final String north;
  final String east;
  final String south;
  final String west;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppStageSizes.compass,
        child: CustomPaint(
          painter: CompassPainter(
            needleAngle: -heading * math.pi / 180,
            letters: [north, east, south, west],
            dial: c.track,
            dialBorder: c.border,
            tick: c.textPrimary,
            tickMinor: c.textMuted,
            hub: c.card,
            ink: c.textPrimary,
            northColor: c.accents.red.solid,
            southColor: c.accents.slate.solid,
          ),
        ),
      ),
    );
  }
}

/// Paints [CompassVisual] on a 200 x 200 canvas scaled to the widget.
class CompassPainter extends CustomPainter {
  const CompassPainter({
    required this.needleAngle,
    required this.letters,
    required this.dial,
    required this.dialBorder,
    required this.tick,
    required this.tickMinor,
    required this.hub,
    required this.ink,
    required this.northColor,
    required this.southColor,
  });

  /// Radians clockwise from the top.
  final double needleAngle;

  /// N, E, S, W.
  final List<String> letters;
  final Color dial;
  final Color dialBorder;
  final Color tick;
  final Color tickMinor;
  final Color hub;
  final Color ink;
  final Color northColor;
  final Color southColor;

  static const _centre = Offset(100, 100);
  static const _radius = 92.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / AppStageSizes.designSquare);
    canvas.drawCircle(_centre, 100, Paint()..color = dial);
    canvas.drawCircle(
      _centre,
      99.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = dialBorder,
    );
    for (var i = 0; i < 36; i++) {
      final major = i % 9 == 0;
      final t = i * math.pi / 18;
      final r1 = _radius - (major ? 10 : 5);
      canvas.drawLine(
        _centre + Offset(_radius * math.sin(t), -_radius * math.cos(t)),
        _centre + Offset(r1 * math.sin(t), -r1 * math.cos(t)),
        Paint()
          ..strokeWidth = major ? 2 : 1
          ..color = major ? tick : tickMinor,
      );
    }
    const spots = [
      Offset(100, 30),
      Offset(172, 100),
      Offset(100, 172),
      Offset(28, 100),
    ];
    for (final (i, letter) in letters.indexed) {
      final painter = TextPainter(
        text: TextSpan(
          text: letter,
          style: AppStageText.cardinal.copyWith(
            color: i == 0 ? northColor : ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        spots[i] - Offset(painter.width / 2, painter.height / 2),
      );
    }
    Offset at(double r, double t) =>
        _centre +
        Offset(r * math.sin(needleAngle + t), -r * math.cos(needleAngle + t));
    final left = at(12, math.pi / 2);
    final right = at(12, -math.pi / 2);
    canvas.drawPath(
      Path()
        ..moveTo(at(40, math.pi).dx, at(40, math.pi).dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close(),
      Paint()..color = southColor,
    );
    canvas.drawPath(
      Path()
        ..moveTo(at(70, 0).dx, at(70, 0).dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close(),
      Paint()..color = northColor,
    );
    canvas.drawCircle(_centre, 7, Paint()..color = hub);
    canvas.drawCircle(
      _centre,
      5.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ink,
    );
  }

  @override
  bool shouldRepaint(CompassPainter old) =>
      old.needleAngle != needleAngle ||
      old.dial != dial ||
      old.tick != tick ||
      old.northColor != northColor ||
      old.letters != letters;
}

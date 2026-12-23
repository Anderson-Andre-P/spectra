import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_test_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// The volume test: the "+" and "−" keys, green once their press was seen.
class VolumeKeysVisual extends StatelessWidget {
  const VolumeKeysVisual({
    super.key,
    required this.upDetected,
    required this.downDetected,
    required this.upGlyph,
    required this.downGlyph,
  });

  final bool upDetected;
  final bool downDetected;
  final String upGlyph;
  final String downGlyph;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _Key(glyph: upGlyph, detected: upDetected),
      SizedBox(width: AppTestSizes.volumeKeyGap),
      _Key(glyph: downGlyph, detected: downDetected),
    ],
  );
}

class _Key extends StatelessWidget {
  const _Key({required this.glyph, required this.detected});

  final String glyph;
  final bool detected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: AppTestSizes.volumeKeyWidth,
      height: AppTestSizes.volumeKeyHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: detected ? c.accent(AppAccent.emerald) : c.track,
        borderRadius: BorderRadius.circular(AppTestSizes.volumeKeyRadius),
      ),
      child: Text(
        glyph,
        style: AppTestText.key.copyWith(
          color: detected ? c.onPrimary : c.textPrimary,
        ),
      ),
    );
  }
}

/// The accelerometer test: a round level whose bubble follows gravity.
/// [x] and [y] are the bubble's offset from the middle as a share of the
/// travel (−1..1, screen coordinates, y down).
class BubbleLevelVisual extends StatelessWidget {
  const BubbleLevelVisual({super.key, required this.x, required this.y});

  static const bubbleKey = ValueKey('bubble-level-bubble');

  final double x;
  final double y;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final side = AppTestSizes.levelDiameter;
    final bubble = AppTestSizes.levelBubble;
    final travel = (side - bubble) / 2;
    final dx = x.clamp(-1.0, 1.0) * travel;
    final dy = y.clamp(-1.0, 1.0) * travel;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _LevelPainter(track: c.track, line: c.border),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(dx, dy),
              child: Container(
                key: bubbleKey,
                width: bubble,
                height: bubble,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accent(AppAccent.blue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelPainter extends CustomPainter {
  const _LevelPainter({required this.track, required this.line});

  final Color track;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = track);
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.hairline;
    canvas
      ..drawCircle(center, radius - AppSizes.hairline / 2, stroke)
      ..drawCircle(center, AppTestSizes.levelRing / 2, stroke)
      ..drawLine(Offset(0, center.dy), Offset(size.width, center.dy), stroke)
      ..drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), stroke);
  }

  @override
  bool shouldRepaint(_LevelPainter old) =>
      old.track != track || old.line != line;
}

/// The charging test: a plug next to a battery filled to [level] (0..1).
class ChargeVisual extends StatelessWidget {
  const ChargeVisual({super.key, required this.level, required this.plugged});

  /// `null` draws the battery empty.
  final double? level;
  final bool plugged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final slate = c.accent(AppAccent.slate);
    final plugColor = plugged ? c.accent(AppAccent.emerald) : slate;
    final inner = AppTestSizes.batteryHeight - 2 * AppTestSizes.batteryInset;
    final fill = (level ?? 0).clamp(0.0, 1.0) * inner;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: AppTestSizes.plugWidth,
          height: AppTestSizes.plugHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: AppTestSizes.plugPin,
                height: AppTestSizes.plugPin * 2.2,
                decoration: BoxDecoration(
                  color: plugColor,
                  borderRadius: AppRadius.brXs,
                ),
              ),
              SizedBox(
                width: AppTestSizes.plugBody,
                child: Container(
                  height: AppTestSizes.plugHeight * .77,
                  decoration: BoxDecoration(
                    color: plugColor,
                    borderRadius: BorderRadius.circular(AppRadius.smPlus),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.mdPlus),
        Container(
          width: AppTestSizes.batteryWidth,
          height: AppTestSizes.batteryHeight,
          // The border is inside the box: the fill sits 7 from its edge.
          padding: EdgeInsets.all(
            AppTestSizes.batteryInset - AppTestSizes.batteryStroke,
          ),
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: c.track,
            borderRadius: BorderRadius.circular(AppTestSizes.batteryRadius),
            border: Border.all(
              color: c.border,
              width: AppTestSizes.batteryStroke,
            ),
          ),
          child: Container(
            key: fillKey,
            height: fill,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                AppTestSizes.batteryFillRadius,
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTestColors.batteryTop, AppTestColors.batteryBottom],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static const fillKey = ValueKey('charge-visual-fill');
}

/// The multi-touch and display visuals sit in their pages; these two are the
/// concentric dots under a finger.
class TouchDot extends StatelessWidget {
  const TouchDot({super.key});

  @override
  Widget build(BuildContext context) {
    final blue = context.colors.accent(AppAccent.blue);
    Widget disc(double d, double alpha) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: blue.withValues(alpha: alpha),
      ),
    );
    return SizedBox.square(
      dimension: AppTestSizes.touchOuter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          disc(AppTestSizes.touchOuter, .13),
          disc(AppTestSizes.touchMid, .33),
          disc(AppTestSizes.touchCore, 1),
        ],
      ),
    );
  }
}

/// The display test's colour samples: [colors] side by side, then the
/// [gradient] when there is one, the shown one outlined in the primary
/// colour.
class SwatchRow extends StatelessWidget {
  const SwatchRow({
    super.key,
    required this.colors,
    required this.current,
    this.gradient,
  });

  final List<Color> colors;
  final int current;

  /// The last sample, after [colors].
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gradient = this.gradient;
    final decorations = [
      for (final color in colors) (color: color, gradient: null as Gradient?),
      if (gradient != null) (color: null as Color?, gradient: gradient),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // A swatch gives up a pixel or two when the card is narrower than
        // the six of them.
        for (final (i, d) in decorations.indexed)
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: AppTestSizes.swatchWidth),
              child: Container(
                height: AppTestSizes.swatchHeight,
                decoration: BoxDecoration(
                  color: d.color,
                  gradient: d.gradient,
                  borderRadius: BorderRadius.circular(
                    AppTestSizes.swatchRadius,
                  ),
                  border: Border.all(
                    color: i == current ? c.primary : c.border,
                    width: i == current
                        ? AppTestSizes.swatchStroke
                        : AppSizes.hairline,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';

/// Stage of the camera tests: a rounded gradient frame with four corner
/// brackets, a focus square (rear camera) or a face circle ([face], front
/// camera) and a zoom pill with [zoomLabel] ("1×").
class ViewfinderVisual extends StatelessWidget {
  const ViewfinderVisual({
    super.key,
    required this.zoomLabel,
    required this.semanticsLabel,
    this.face = false,
    this.focus = Alignment.center,
  });

  final String zoomLabel;
  final String semanticsLabel;
  final bool face;

  /// Where the focus square sits in the frame (rear camera only).
  final Alignment focus;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      // 300 wide at most, and narrower (keeping the proportions) when the
      // card leaves less room.
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppStageSizes.viewfinderWidth),
        child: AspectRatio(
          aspectRatio:
              AppStageSizes.designFrameWidth / AppStageSizes.designFrameHeight,
          child: CustomPaint(
            painter: ViewfinderPainter(
              gradient: dark ? AppStageInk.frameDark : AppStageInk.frameLight,
              zoomLabel: zoomLabel,
              face: face,
              focus: focus,
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints [ViewfinderVisual] on a 300 x 190 canvas scaled to the widget.
class ViewfinderPainter extends CustomPainter {
  const ViewfinderPainter({
    required this.gradient,
    required this.zoomLabel,
    required this.face,
    required this.focus,
  });

  final List<Color> gradient;
  final String zoomLabel;
  final bool face;
  final Alignment focus;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / AppStageSizes.designFrameWidth);
    const w = AppStageSizes.designFrameWidth;
    const h = AppStageSizes.designFrameHeight;
    const frame = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        frame,
        const Radius.circular(AppStageSizes.designFrameRadius),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradient,
        ).createShader(frame),
    );
    final bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = AppStageInk.onFrame;
    for (final (x, y, dx, dy) in const [
      (16.0, 16.0, 1.0, 1.0),
      (284.0, 16.0, -1.0, 1.0),
      (16.0, 174.0, 1.0, -1.0),
      (284.0, 174.0, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + dx * 22, y)
          ..lineTo(x, y)
          ..lineTo(x, y + dy * 22),
        bracket,
      );
    }
    if (face) {
      canvas.drawCircle(
        const Offset(150, 80),
        54.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppStageInk.faceRing,
      );
    } else {
      // 54 square whose centre follows [focus] inside the corner brackets.
      final centre = Offset(
        150 + focus.x * (150 - 16 - 27),
        95 + focus.y * (95 - 16 - 27),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: centre, width: 53, height: 53),
          const Radius.circular(AppStageSizes.designFocusRadius),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppStageInk.focus,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(130, 150, 40, 26),
        const Radius.circular(AppStageSizes.designZoomRadius),
      ),
      Paint()..color = AppStageInk.zoomPill,
    );
    final text = TextPainter(
      text: TextSpan(text: zoomLabel, style: AppStageText.zoom),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset(150 - text.width / 2, 163 - text.height / 2));
  }

  @override
  bool shouldRepaint(ViewfinderPainter old) =>
      old.gradient != gradient ||
      old.zoomLabel != zoomLabel ||
      old.face != face ||
      old.focus != focus;
}

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Stage of the gyroscope test: three concentric rings (violet, blue,
/// emerald) and a violet core. Each ring carries a marker that turns at the
/// rate of one axis ([rateZ] the outer ring, [rateY] the middle, [rateX]
/// the inner), in radians per second; a marker fades in with the rate, so a
/// still phone shows the plain rings.
class GyroscopeVisual extends StatefulWidget {
  const GyroscopeVisual({
    super.key,
    required this.rateX,
    required this.rateY,
    required this.rateZ,
    required this.semanticsLabel,
  });

  final double rateX;
  final double rateY;
  final double rateZ;
  final String semanticsLabel;

  @override
  State<GyroscopeVisual> createState() => _GyroscopeVisualState();
}

class _GyroscopeVisualState extends State<GyroscopeVisual>
    with SingleTickerProviderStateMixin {
  final _angles = ValueNotifier<List<double>>(const [0, 0, 0]);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  bool get _moving =>
      widget.rateX != 0 || widget.rateY != 0 || widget.rateZ != 0;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(GyroscopeVisual old) {
    super.didUpdateWidget(old);
    _syncTicker();
  }

  void _syncTicker() {
    if (_moving && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!_moving && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    final dt =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    final a = _angles.value;
    _angles.value = [
      a[0] + widget.rateZ * dt,
      a[1] + widget.rateY * dt,
      a[2] + widget.rateX * dt,
    ];
  }

  @override
  void dispose() {
    _ticker.dispose();
    _angles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accents = context.colors.accents;
    return Semantics(
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppStageSizes.gyro,
        child: CustomPaint(
          painter: GyroscopePainter(
            angles: _angles,
            rates: [widget.rateZ, widget.rateY, widget.rateX],
            outer: accents.violet.solid,
            middle: accents.blue.solid,
            inner: accents.emerald.solid,
          ),
        ),
      ),
    );
  }
}

/// Paints [GyroscopeVisual] on a 170 x 170 canvas scaled to the widget.
class GyroscopePainter extends CustomPainter {
  GyroscopePainter({
    required this.angles,
    required this.rates,
    required this.outer,
    required this.middle,
    required this.inner,
  }) : super(repaint: angles);

  /// Accumulated angle of the outer, middle and inner marker, in radians.
  final ValueListenable<List<double>> angles;

  /// Rates of the same three rings, in radians per second.
  final List<double> rates;
  final Color outer;
  final Color middle;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / AppStageSizes.designGyro);
    const centre = Offset(85, 85);
    final colors = [outer, middle, inner];
    // Ring diameters 140, 100, 60; the 6 stroke is centred on the circle.
    const diameters = [140.0, 100.0, 60.0];
    const alphas = [.333, .467, .6];
    for (var i = 0; i < 3; i++) {
      final r = diameters[i] / 2;
      canvas.drawCircle(
        centre,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = colors[i].withValues(alpha: alphas[i]),
      );
      final fade = (rates[i].abs() / .5).clamp(0.0, 1.0);
      if (fade > 0) {
        final t = angles.value[i];
        canvas.drawCircle(
          centre + Offset(r * math.sin(t), -r * math.cos(t)),
          5,
          Paint()..color = colors[i].withValues(alpha: fade),
        );
      }
    }
    canvas.drawCircle(centre, 10, Paint()..color = outer);
  }

  @override
  bool shouldRepaint(GyroscopePainter old) =>
      old.outer != outer ||
      old.middle != middle ||
      old.inner != inner ||
      old.rates != rates;
}

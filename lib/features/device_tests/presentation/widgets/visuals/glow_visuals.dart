import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_test_tokens.dart';
import '../../../../../core/theme/theme_context.dart';
import 'phone_icon.dart';
import 'rings.dart';

/// The flashlight test: four amber circles, as the design draws them at
/// rest; while the LED is [on] the rings glow stronger and the core gets a
/// halo, so the state never rests on colour alone.
class TorchVisual extends StatelessWidget {
  const TorchVisual({super.key, required this.on});

  /// Alpha of the core when the LED is off.
  static const offCoreAlpha = .6;

  final bool on;

  @override
  Widget build(BuildContext context) {
    // Off, the design's amber rings; on, the same rings twice as strong.
    Color tone(double alpha) => AppTestColors.torch.withValues(
      alpha: on ? math.min(alpha * 2, 1) : alpha,
    );
    return RingsVisual(
      side: AppTestSizes.torchOuter,
      rings: [
        RingSpec.fill(AppTestSizes.torchOuter, tone(.08)),
        RingSpec.fill(AppTestSizes.torchMid, tone(.16)),
        RingSpec.fill(AppTestSizes.torchInner, tone(.33)),
        RingSpec.fill(
          AppTestSizes.torchCore,
          on
              ? AppTestColors.torch
              : AppTestColors.torch.withValues(alpha: offCoreAlpha),
        ),
      ],
    );
  }
}

/// The vibration test: three violet rings around a violet core that shows
/// [label] (the length of the pattern); the design's tones at rest, twice as
/// strong with a solid core while [active].
class PulseVisual extends StatelessWidget {
  const PulseVisual({super.key, required this.active, required this.label});

  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final violet = c.accent(AppAccent.violet);
    Color tone(double alpha) =>
        violet.withValues(alpha: active ? math.min(alpha * 1.8, 1) : alpha);
    return RingsVisual(
      side: AppTestSizes.pulseOuter,
      rings: [
        RingSpec.stroke(
          AppTestSizes.pulseOuter,
          tone(.13),
          AppTestSizes.pulseStroke,
        ),
        RingSpec.stroke(
          AppTestSizes.pulseMid,
          tone(.27),
          AppTestSizes.pulseStroke,
        ),
        RingSpec.stroke(
          AppTestSizes.pulseInner,
          tone(.47),
          AppTestSizes.pulseStroke,
        ),
        RingSpec.fill(
          AppTestSizes.pulseCore,
          active ? violet : violet.withValues(alpha: .6),
        ),
      ],
      child: Text(
        label,
        style: AppTestText.pulseLabel.copyWith(color: c.onPrimary),
      ),
    );
  }
}

/// How far the fingerprint test is.
enum FingerprintVisualState { idle, recognized, rejected }

/// The fingerprint test: five indigo rings closing on a dot; green once
/// recognized, red when rejected.
class FingerprintVisual extends StatelessWidget {
  const FingerprintVisual({super.key, required this.state});

  final FingerprintVisualState state;

  static const _diameters = [150.0, 120.0, 92.0, 66.0, 44.0];
  static const _alphas = [.2, .33, .47, .6, .8];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = switch (state) {
      FingerprintVisualState.idle => c.accent(AppAccent.indigo),
      FingerprintVisualState.recognized => c.accent(AppAccent.emerald),
      FingerprintVisualState.rejected => c.accent(AppAccent.red),
    };
    final scale = AppTestSizes.fingerprintOuter / _diameters.first;
    return RingsVisual(
      side: AppTestSizes.fingerprintOuter,
      rings: [
        for (final (i, d) in _diameters.indexed)
          RingSpec.stroke(
            d * scale,
            tone.withValues(alpha: _alphas[i]),
            AppTestSizes.fingerprintStroke,
          ),
        RingSpec.fill(AppTestSizes.fingerprintCore, tone),
      ],
    );
  }
}

/// The proximity test: a phone inside two green rings; the rings are green
/// while something is [near] (stronger) and softer while it is far.
class ProximityVisual extends StatelessWidget {
  const ProximityVisual({super.key, required this.near});

  final bool near;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final green = c.accent(AppAccent.emerald);
    Color tone(double alpha) =>
        green.withValues(alpha: near ? alpha * 2 : alpha);
    return RingsVisual(
      side: AppTestSizes.proximityRingOuter,
      rings: [
        RingSpec.fill(AppTestSizes.proximityRingOuter, tone(.09)),
        RingSpec.fill(AppTestSizes.proximityRingInner, tone(.2)),
      ],
      child: PhoneIcon(
        width: AppTestSizes.proximityPhoneWidth,
        height: AppTestSizes.proximityPhoneHeight,
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_test_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Rounded vertical bars spread over the width, centred on one line.
class _Bars extends StatelessWidget {
  const _Bars({required this.heights, required this.color, required this.box});

  final List<double> heights;
  final Color color;

  /// The height of the band the bars are centred in.
  final double box;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: box,
    width: double.infinity,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final h in heights)
          Container(
            width: AppTestSizes.waveBar,
            height: math.max(h, AppTestSizes.waveBarMin),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppTestSizes.waveBarRadius),
            ),
          ),
      ],
    ),
  );
}

/// The loudspeaker and call-speaker tests: a sound wave, blue at full
/// strength while the tone is [playing] and softer at rest.
class SoundWaveVisual extends StatelessWidget {
  const SoundWaveVisual({super.key, required this.playing});

  final bool playing;

  /// Heights as a share of the tallest bar, from the design.
  static const _shape = [
    .2,
    .34,
    .52,
    .7,
    .9,
    .7,
    .52,
    .8,
    1.0,
    .76,
    .52,
    .34,
    .6,
    .84,
    .6,
    .38,
    .24,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _Bars(
      heights: [for (final f in _shape) f * AppTestSizes.wavePeak],
      color: c.accent(AppAccent.blue).withValues(alpha: playing ? 1 : .5),
      box: AppTestSizes.waveHeight,
    );
  }
}

/// The microphone test: the last [levels] (0..1, newest last) as green
/// bars; before any level it shows a resting wave in softer green.
class MicLevelVisual extends StatelessWidget {
  const MicLevelVisual({super.key, required this.levels});

  /// How many bars the visual shows.
  static const barCount = 15;

  final List<double> levels;

  static const _resting = [
    .22,
    .38,
    .55,
    .75,
    .6,
    .88,
    .7,
    .5,
    .8,
    .65,
    .42,
    .58,
    .35,
    .48,
    .28,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final recent = levels.length > barCount
        ? levels.sublist(levels.length - barCount)
        : levels;
    final shown = recent.isEmpty
        ? _resting
        : [for (var i = 0; i < barCount - recent.length; i++) 0.0, ...recent];
    return _Bars(
      heights: [for (final f in shown) f * AppTestSizes.micHeight],
      color: c
          .accent(AppAccent.emerald)
          .withValues(alpha: recent.isEmpty ? .5 : 1),
      box: AppTestSizes.micHeight,
    );
  }
}

/// The light-sensor test: the reading in big type over a dark-to-bright
/// scale with a marker (a log scale: 0 to [maxLux]) and its legend.
class LuxScaleVisual extends StatelessWidget {
  const LuxScaleVisual({
    super.key,
    required this.reading,
    required this.lux,
    required this.minLabel,
    required this.unitLabel,
    required this.maxLabel,
  });

  static const maxLux = 10000.0;
  static const markerKey = ValueKey('lux-marker');

  /// The formatted reading ("312").
  final String reading;

  /// The reading as a number; `null` hides the marker.
  final double? lux;
  final String minLabel;
  final String unitLabel;
  final String maxLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final value = lux;
    final share = value == null
        ? 0.0
        : (math.log(1 + math.max(value, 0)) / math.log(1 + maxLux)).clamp(
            0.0,
            1.0,
          );
    final legend = AppTestText.legend.copyWith(color: c.textMuted);
    return Padding(
      // The marker overhangs the bar's ends a little.
      padding: EdgeInsets.symmetric(horizontal: AppTestSizes.luxInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            reading,
            textAlign: TextAlign.center,
            style: AppTestText.bigReading.copyWith(color: c.textPrimary),
          ),
          SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final marker = AppTestSizes.luxMarker;
              return SizedBox(
                height: marker,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: AppTestSizes.luxBar,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppTestSizes.luxBarRadius,
                        ),
                        gradient: LinearGradient(
                          colors: AppTestColors.luxScale(dark: dark),
                        ),
                      ),
                    ),
                    if (value != null)
                      Positioned(
                        key: markerKey,
                        left: share * (constraints.maxWidth - marker),
                        child: Container(
                          width: marker,
                          height: marker,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.card,
                            border: Border.all(
                              color: c.textPrimary,
                              width: AppTestSizes.luxMarkerStroke,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(minLabel, style: legend),
              Text(unitLabel, style: legend),
              Text(maxLabel, style: legend),
            ],
          ),
        ],
      ),
    );
  }
}

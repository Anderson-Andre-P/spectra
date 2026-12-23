import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';

/// A phone drawn with the proportions of its screen ([widthPx] by
/// [heightPx]): a dark frame around a gradient screen, with [label] (the
/// refresh rate) in the middle, the width over it and the height beside it.
class PhonePreview extends StatelessWidget {
  const PhonePreview({
    super.key,
    required this.widthPx,
    required this.heightPx,
    required this.widthLabel,
    required this.heightLabel,
    this.label,
  });

  final int widthPx;
  final int heightPx;

  /// The text over the phone (`1344 px`) and beside it (`2992 px`).
  final String widthLabel;
  final String heightLabel;

  /// Written on the screen.
  final String? label;

  static const frameKey = ValueKey('phone-preview-frame');

  /// The size of the frame: [AppSizes.phoneWidth] wide, unless the screen
  /// is so tall that it would pass [AppSizes.phoneMaxHeight].
  static Size frameSize(int widthPx, int heightPx) {
    final (w, h) = (widthPx.toDouble(), heightPx.toDouble());
    if (w <= 0 || h <= 0) return Size.square(AppSizes.phoneWidth);
    final ratio = h / w;
    final width = AppSizes.phoneWidth;
    return width * ratio > AppSizes.phoneMaxHeight
        ? Size(AppSizes.phoneMaxHeight / ratio, AppSizes.phoneMaxHeight)
        : Size(width, width * ratio);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = frameSize(widthPx, heightPx);
    final label = this.label;
    final caption = AppTypography.phoneLabel.copyWith(color: c.textMuted);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widthLabel, style: caption),
            SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              key: frameKey,
              decoration: BoxDecoration(
                color: c.textPrimary,
                borderRadius: AppRadius.brPhone,
              ),
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.phoneBezel),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppPhoneInk.top, AppPhoneInk.bottom],
                      ),
                      borderRadius: AppRadius.brSpec,
                    ),
                    child: Center(
                      child: label == null
                          ? null
                          : Text(
                              label,
                              style: AppTypography.labelMedium.copyWith(
                                color: AppHeroInk.strong,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(width: AppSpacing.md),
        Text(heightLabel, style: caption),
      ],
    );
  }
}

/// The refresh rates a screen supports as pills: the one in use is filled.
class RatePills extends StatelessWidget {
  const RatePills({
    super.key,
    required this.rates,
    required this.current,
    required this.format,
  });

  final List<double> rates;

  /// The rate in use now; `null` when the phone does not say.
  final double? current;

  /// How a rate reads (`120`).
  final String Function(double rate) format;

  static const selectedKey = ValueKey('rate-pills-selected');

  /// The pills share the row as if there were at least this many.
  static const _minSlots = 4;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sorted = [...rates]..sort();
    return Row(
      children: [
        for (final (i, rate) in sorted.indexed) ...[
          if (i > 0) SizedBox(width: AppSpacing.xsPlus),
          Expanded(
            child: Builder(
              builder: (context) {
                final on = current != null && (rate - current!).abs() < 0.5;
                return DecoratedBox(
                  key: on ? selectedKey : null,
                  decoration: BoxDecoration(
                    color: on ? c.accent(AppAccent.amber) : c.track,
                    borderRadius: AppRadius.brFull,
                  ),
                  child: SizedBox(
                    height: AppSizes.sectionTab,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          format(rate),
                          maxLines: 1,
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: on ? AppHeroInk.strong : c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        // A screen with one or two rates does not stretch them over the row.
        if (sorted.length < _minSlots) Spacer(flex: _minSlots - sorted.length),
      ],
    );
  }
}

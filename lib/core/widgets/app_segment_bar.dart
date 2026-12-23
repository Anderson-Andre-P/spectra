import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// One slice of an [AppSegmentBar] or an `AppDonutChart`: a [value] (any
/// unit, only the proportions matter) in an [accent].
@immutable
class AppSegment {
  const AppSegment({required this.value, required this.accent});

  final double value;
  final AppAccent accent;
}

/// Horizontal bar split into [segments] with a small gap between them
/// (storage: apps / media / system / free). When [total] is given and
/// larger than the sum, the rest is left as the track. Segments of zero or
/// less are skipped. A screen reader hears [semanticLabel] only.
class AppSegmentBar extends StatelessWidget {
  const AppSegmentBar({
    super.key,
    required this.segments,
    this.total,
    this.semanticLabel,
  });

  final List<AppSegment> segments;
  final double? total;
  final String? semanticLabel;

  static const trackKey = ValueKey('app-segment-bar-track');

  /// Proportion of each drawn segment, in order, plus the rest as the last
  /// entry (0 when the bar is full).
  static List<double> shares(List<AppSegment> segments, double? total) {
    final used = [
      for (final s in segments)
        if (s.value > 0 && s.value.isFinite) s.value,
    ];
    final sum = used.fold(0.0, (a, b) => a + b);
    final whole = total != null && total > sum ? total : sum;
    if (whole <= 0) return [0];
    return [for (final v in used) v / whole, (whole - sum) / whole];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final drawn = [
      for (final s in segments)
        if (s.value > 0 && s.value.isFinite) s,
    ];
    final shares = AppSegmentBar.shares(segments, total);
    final rest = shares.last;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: ClipRRect(
        borderRadius: AppRadius.brFull,
        child: SizedBox(
          height: AppSizes.segmentBar,
          child: ColoredBox(
            key: trackKey,
            color: c.track,
            child: Row(
              children: [
                for (var i = 0; i < drawn.length; i++) ...[
                  if (i > 0) SizedBox(width: AppSizes.segmentGap),
                  Expanded(
                    flex: _flex(shares[i]),
                    child: ColoredBox(
                      color: c.accent(drawn[i].accent),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
                if (rest > 0)
                  Expanded(flex: _flex(rest), child: const SizedBox()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static int _flex(double share) => (share * 10000).round().clamp(1, 10000);
}

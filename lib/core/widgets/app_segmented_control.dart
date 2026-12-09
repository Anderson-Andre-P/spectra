import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_interactive.dart';

/// Pill-style segmented control for slices of the same content or a choice
/// among a few values — Claro / Escuro / Sistema (design system). The track
/// is sunken ([AppSizes.segmentTrack] tall); each option is a
/// [AppSizes.segment] pill with a 44 px touch target inside the track. The
/// selected option is a solid primary pill with bold white
/// (`onPrimary`) text, in both themes; the others are bold muted text.
/// For different content of one object use `AppTabs`.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.framed = false,
  });

  /// The sunken track behind the options.
  static const trackKey = ValueKey('app-segmented-control-track');

  final List<(T value, String label)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// On the page instead of inside a card: the track takes the card
  /// surface and a 1px border (the Home's period selector).
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      key: trackKey,
      constraints: BoxConstraints(minHeight: AppSizes.segmentTrack),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: framed ? c.card : c.sunken,
        borderRadius: AppRadius.brMd,
        border: framed ? Border.all(color: c.border) : null,
      ),
      child: Row(
        children: [
          for (final (i, (value, label)) in options.indexed) ...[
            if (i > 0) SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _Segment(
                label: label,
                selected: value == selected,
                onTap: () => onChanged(value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One option: a pill of the designed height. [AppInteractive] gives it an
/// invisible 44 px touch target, which fits inside the 46 px track, so taps
/// just above or below the pill still count and the layout does not grow.
class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        enabled: true,
        child: AppInteractive(
          onTap: onTap,
          borderRadius: AppRadius.brSmPlus,
          ringInside: true,
          // The ring sits inside the pill: white on the solid fill.
          ringColor: selected ? c.onPrimary : null,
          surface: (state) => (
            color: selected ? c.primary : Colors.transparent,
            border: null,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, state) => ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: AppSizes.segment,
              minWidth: double.infinity,
            ),
            child: Center(
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTypography.label.copyWith(
                    color: selected ? c.onPrimary : c.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_interactive.dart';

/// Pill-style segmented control for slices of the same content or a choice
/// among a few values — Claro / Escuro / Sistema (design system). The track
/// is sunken; the selected option is a solid primary pill with bold
/// [AppColors.onPrimary] text (white on blue, both themes).
/// For different content of one object use `AppTabs`.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<(T value, String label)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(color: c.sunken, borderRadius: AppRadius.brMd),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: _Segment(
                label: label,
                selected: value == selected,
                onTap: () => onChanged(value),
              ),
            ),
        ],
      ),
    );
  }
}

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
          borderRadius: AppRadius.brSm,
          ringInside: true,
          surface: (state) => (
            color: selected ? c.primary : Colors.transparent,
            border: null,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, state) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSizes.field),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style:
                      (selected
                              ? AppTypography.label
                              : AppTypography.labelMedium)
                          .copyWith(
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

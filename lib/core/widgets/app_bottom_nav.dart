import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_interactive.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Square bottom bar: a 1px top border, then a 60 high row of tabs spread
/// across the width, then the system inset. The selected tab is a tinted pill
/// with its icon and label side by side; the others are icon-only (their
/// label is kept for screen readers).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            key: const ValueKey('bottom-nav-border'),
            decoration: BoxDecoration(color: c.border),
            child: const SizedBox(
              height: AppSizes.hairline,
              width: double.infinity,
            ),
          ),
          // The bar's height is fixed by the design system, so its label
          // scales at most 1.5× (as platform tab bars do); the screens above
          // take the full 200%.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppSizes.barTextScaleMax,
            child: SizedBox(
              height: AppSizes.navTabs,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      if (i == currentIndex)
                        Flexible(child: _selected(c, i))
                      else
                        _unselected(c.textMuted, i),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }

  Widget _selected(AppColors c, int i) {
    final color = c.primaryForeground;
    final item = items[i];
    return Semantics(
      key: ValueKey('bottom-nav-tab-$i'),
      selected: true,
      button: true,
      excludeSemantics: true,
      label: item.label,
      onTap: () => onTap(i),
      // The pill can be drawn under 44 on a narrow screen; the touch target
      // never is.
      child: AppTapTarget(
        child: InkWell(
          borderRadius: AppRadius.brXl,
          onTap: () => onTap(i),
          child: DecoratedBox(
            key: const ValueKey('bottom-nav-pill'),
            decoration: BoxDecoration(
              color: c.primarySubtle,
              borderRadius: AppRadius.brXl,
            ),
            child: SizedBox(
              height: AppSizes.navPill,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: AppSizes.icon, color: color),
                    SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.navLabel.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _unselected(Color color, int i) {
    final item = items[i];
    return Semantics(
      key: ValueKey('bottom-nav-tab-$i'),
      selected: false,
      button: true,
      excludeSemantics: true,
      label: item.label,
      onTap: () => onTap(i),
      child: AppTapTarget(
        child: InkWell(
          borderRadius: AppRadius.brXl,
          onTap: () => onTap(i),
          child: SizedBox(
            width: AppSizes.navTab,
            height: AppSizes.navPill,
            child: Icon(item.icon, size: AppSizes.icon, color: color),
          ),
        ),
      ),
    );
  }
}

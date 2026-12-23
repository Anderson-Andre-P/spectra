import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_interactive.dart';
import 'app_tabs.dart';

export 'app_tabs.dart' show AppTab;

/// Pill tab bar for the sections of a page (System / Device / Network...).
/// The active pill is filled with the primary colour, the others sit on the
/// track. Scrolls sideways when the tabs do not fit. Use `AppTabs` for the
/// underlined style.
class AppSectionTabs extends StatelessWidget {
  const AppSectionTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  final List<AppTab> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  static const activeKey = ValueKey('app-section-tabs-active');

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.sm),
          _Pill(
            tab: tabs[i],
            selected: i == selected,
            onTap: () => onChanged(i),
          ),
        ],
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.tab, required this.selected, required this.onTap});

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.onPrimary : c.textSecondary;
    final count = tab.count;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        enabled: true,
        child: AppInteractive(
          onTap: onTap,
          borderRadius: AppRadius.brFull,
          surface: (_) => (
            color: Colors.transparent,
            border: null,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, state) => SizedBox(
            height: AppSizes.minTouchTarget,
            child: Center(
              child: DecoratedBox(
                key: selected ? AppSectionTabs.activeKey : null,
                decoration: BoxDecoration(
                  color: selected ? c.primary : c.track,
                  borderRadius: AppRadius.brFull,
                ),
                child: SizedBox(
                  height: AppSizes.sectionTab,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        count == null ? tab.label : '${tab.label} $count',
                        maxLines: 1,
                        style: AppTypography.pill.copyWith(color: fg),
                      ),
                    ),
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

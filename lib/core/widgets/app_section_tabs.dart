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
class AppSectionTabs extends StatefulWidget {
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
  State<AppSectionTabs> createState() => _AppSectionTabsState();
}

class _AppSectionTabsState extends State<AppSectionTabs> {
  final _active = GlobalKey();

  @override
  void initState() {
    super.initState();
    _showActive();
  }

  @override
  void didUpdateWidget(AppSectionTabs old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _showActive();
  }

  /// Scrolls the selected pill into view if it is not (a visible one stays
  /// where it is), once the frame has laid it out.
  void _showActive() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = _active.currentContext;
    if (!mounted || context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: AppDurations.toggle,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var i = 0; i < widget.tabs.length; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.sm),
          KeyedSubtree(
            key: i == widget.selected ? _active : null,
            child: _Pill(
              tab: widget.tabs[i],
              selected: i == widget.selected,
              onTap: () => widget.onChanged(i),
            ),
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
                  color: selected ? c.primary : c.card,
                  border: selected ? null : Border.all(color: c.border),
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

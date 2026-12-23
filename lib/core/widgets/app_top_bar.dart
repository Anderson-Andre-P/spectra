import 'package:material_ui/material_ui.dart';

import '../constants/strings/common_strings.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Screen top bar (design system, section 20): title on the screen
/// background, optional back and actions. [brand] shows the title as the
/// product name in primary; [leading] replaces the back button (a menu).
/// With [circleBack] the back button is the redesign's round, bordered one.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = false,
    this.onBack,
    this.brand = false,
    this.leading,
    this.circleBack = false,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBack;

  /// Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;
  final bool brand;
  final Widget? leading;
  final bool circleBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead =
        leading ??
        (showBack && circleBack
            ? _CircleBack(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
              )
            : showBack
            ? IconButton(
                tooltip: CommonStrings.of(context).back,
                icon: Icon(
                  Icons.arrow_back,
                  size: AppSizes.iconTopBar,
                  color: c.textPrimary,
                ),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              )
            : null);
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: lead == null ? AppSpacing.xl : 0,
      leading: lead,
      leadingWidth: showBack && circleBack && leading == null
          ? _CircleBack.slot
          : null,
      title: Text(
        title,
        style: (brand ? AppTypography.title : AppTypography.heading).copyWith(
          color: brand ? c.primary : c.textPrimary,
        ),
      ),
      actions: actions,
    );
  }
}

/// The redesign's back button: an arrow in a bordered circle, inside a
/// touch target of at least [AppSizes.minTouchTarget].
class _CircleBack extends StatelessWidget {
  const _CircleBack({required this.onTap});

  final VoidCallback onTap;

  /// The width the app bar gives it: the screen margin, the target and a
  /// gap before the title.
  static double get slot =>
      AppSpacing.xl +
      AppSizes.minTouchTarget +
      AppSpacing.md -
      AppSpacing.xxsPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: AppSpacing.xl),
      child: Tooltip(
        message: CommonStrings.of(context).back,
        child: Semantics(
          button: true,
          label: CommonStrings.of(context).back,
          excludeSemantics: true,
          child: InkResponse(
            onTap: onTap,
            radius: AppSizes.minTouchTarget / 2,
            child: SizedBox.square(
              dimension: AppSizes.minTouchTarget,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.border),
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.backCircle,
                    child: Icon(
                      Icons.arrow_back,
                      size: AppSizes.iconTopBar,
                      color: c.textPrimary,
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

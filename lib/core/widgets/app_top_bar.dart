import 'package:material_ui/material_ui.dart';

import '../constants/strings/common_strings.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Screen top bar (design system, section 20): title on the screen
/// background, optional back and actions. [brand] shows the title as the
/// product name in primary; [leading] replaces the back button (a menu).
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = false,
    this.onBack,
    this.brand = false,
    this.leading,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBack;

  /// Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;
  final bool brand;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead =
        leading ??
        (showBack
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

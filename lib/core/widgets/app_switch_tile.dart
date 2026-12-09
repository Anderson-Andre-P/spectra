import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_icon_box.dart';
import 'app_interactive.dart';
import 'app_switch.dart';

/// Settings row with an icon, a title, a short explanation and an
/// [AppSwitch]. The whole row toggles, and a screen reader hears one
/// switch carrying the title and the explanation.
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      toggled: value,
      label: title,
      hint: subtitle,
      onTap: () => onChanged(!value),
      child: ExcludeSemantics(
        child: AppInteractive(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.zero,
          ringInside: true,
          surface: (state) => (
            color: state.pressed ? c.primarySubtle : Colors.transparent,
            border: null,
            shadows: const <BoxShadow>[],
          ),
          builder: (_, _) => Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.mdPlus,
            ),
            child: Row(
              children: [
                AppIconBox(
                  icon: icon,
                  size: AppSizes.settingsIcon,
                  borderRadius: AppRadius.brSmPlus,
                  iconSize: AppSizes.settingsGlyph,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.rowTitle.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                AppSwitch(value: value),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

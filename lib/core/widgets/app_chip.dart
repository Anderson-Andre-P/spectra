import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Rounded label for a spec or a tag ("Wi-Fi 6", "AArch64"): the
/// [accent]'s tint behind its solid colour, or the primary subtle blue
/// when no accent is given. The text comes from the caller.
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.accent, this.icon});

  final String label;
  final AppAccent? accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = this.accent;
    final bg = accent == null ? c.primarySubtle : c.accentTint(accent);
    final fg = accent == null ? c.primaryForeground : c.accent(accent);
    final icon = this.icon;
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.brFull),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.chipHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xsPlus,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconChip, color: fg),
                SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.pill.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chips flowing over as many lines as they need.
class AppChipWrap extends StatelessWidget {
  const AppChipWrap({super.key, required this.chips});

  final List<AppChip> chips;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: chips);
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../domain/entities/app_preferences.dart';
import '../settings_strings.dart';

/// The name of [choice] as shown in the list: a language in its own
/// language, only "system" is translated.
String languageName(SettingsStrings s, LanguageChoice choice) =>
    switch (choice) {
      LanguageChoice.system => s.system,
      LanguageChoice.ptBr => SettingsStrings.languagePtBr,
      LanguageChoice.enUs => SettingsStrings.languageEnUs,
      LanguageChoice.es => SettingsStrings.languageEs,
    };

/// Bottom sheet with one radio row per language choice.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LanguageChoice selected;
  final ValueChanged<LanguageChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = SettingsStrings.of(context);
    final c = context.colors;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Text(
              s.language,
              style: AppTypography.heading.copyWith(color: c.textPrimary),
            ),
          ),
          for (final choice in LanguageChoice.values)
            MergeSemantics(
              child: Semantics(
                selected: choice == selected,
                inMutuallyExclusiveGroup: true,
                child: AppListTile(
                  title: languageName(s, choice),
                  trailing: Icon(
                    choice == selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: AppSizes.iconTopBar,
                    color: choice == selected
                        ? c.primaryForeground
                        : c.textMuted,
                  ),
                  onTap: () => onSelected(choice),
                ),
              ),
            ),
          SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

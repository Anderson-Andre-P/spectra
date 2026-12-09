import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_switch_tile.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/background_history_bloc.dart';
import '../../application/preferences_bloc.dart';
import '../../domain/entities/app_preferences.dart';
import '../settings_strings.dart';
import '../widgets/language_sheet.dart';

/// Settings: theme, language, the background history switch and the help and
/// legal entries. Reads [PreferencesBloc] from the context, and
/// [BackgroundHistoryBloc] too when [showBackgroundHistory] is on.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onBack,
    required this.onOpenHelp,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    required this.onOpenAbout,
    this.showBackgroundHistory = false,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenHelp;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenAbout;

  /// Whether the platform has a background history service; the row is
  /// hidden where it has not (iOS).
  final bool showBackgroundHistory;

  void _pickLanguage(BuildContext context, LanguageChoice current) {
    final bloc = context.read<PreferencesBloc>();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => LanguageSheet(
        selected: current,
        onSelected: (choice) {
          bloc.add(LanguageChanged(choice));
          Navigator.of(sheet).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsStrings.of(context);
    final c = context.colors;
    final prefs = context.watch<PreferencesBloc>().state.prefs;
    final divider = Divider(height: 1, thickness: 1, color: c.border);
    Widget link(IconData icon, String title, VoidCallback onTap) => AppListTile(
      leading: AppIconBox(icon: icon),
      title: title,
      trailing: Icon(Icons.chevron_right, color: c.textMuted),
      onTap: onTap,
    );
    return Scaffold(
      appBar: AppTopBar(title: s.title, showBack: true, onBack: onBack),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.x2l,
        ),
        children: [
          SectionOverline(s.appearance),
          SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.theme,
                        style: AppTypography.labelMedium.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),
                      AppSegmentedControl<ThemeChoice>(
                        options: [
                          (ThemeChoice.light, s.themeLight),
                          (ThemeChoice.dark, s.themeDark),
                          (ThemeChoice.system, s.system),
                        ],
                        selected: prefs.theme,
                        onChanged: (choice) => context
                            .read<PreferencesBloc>()
                            .add(ThemeChanged(choice)),
                      ),
                    ],
                  ),
                ),
                divider,
                AppListTile(
                  title: s.language,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          languageName(s, prefs.language),
                          style: AppTypography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: c.textMuted),
                    ],
                  ),
                  onTap: () => _pickLanguage(context, prefs.language),
                ),
              ],
            ),
          ),
          if (showBackgroundHistory) ...[
            SizedBox(height: AppSpacing.x2l),
            SectionOverline(s.data),
            SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: EdgeInsets.zero,
              // "Parar" in the notification turns the switch off natively:
              // read it again whenever the screen is seen again.
              child: AppVisibilityListener(
                onVisibilityChanged: (visible) {
                  if (visible) {
                    context.read<BackgroundHistoryBloc>().add(
                      const BackgroundHistoryRefreshed(),
                    );
                  }
                },
                child:
                    BlocBuilder<BackgroundHistoryBloc, BackgroundHistoryState>(
                      builder: (context, state) => AppSwitchTile(
                        icon: Icons.history,
                        title: s.backgroundHistory,
                        subtitle: s.backgroundHistoryHint,
                        value: state.enabled,
                        onChanged: (on) => context
                            .read<BackgroundHistoryBloc>()
                            .add(BackgroundHistoryToggled(on)),
                      ),
                    ),
              ),
            ),
          ],
          SizedBox(height: AppSpacing.x2l),
          SectionOverline(s.helpAndInfo),
          SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                link(Icons.help_outline, s.helpCenter, onOpenHelp),
                divider,
                link(Icons.description_outlined, s.terms, onOpenTerms),
                divider,
                link(Icons.privacy_tip_outlined, s.privacy, onOpenPrivacy),
                divider,
                link(Icons.info_outline, s.about, onOpenAbout),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

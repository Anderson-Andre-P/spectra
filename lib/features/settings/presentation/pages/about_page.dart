import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/assets/app_vectors.dart';
import '../../../../core/constants/contact.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/about_bloc.dart';
import '../about_strings.dart';

/// The About screen: the app, its version (read from the platform), what it
/// does with data, and the open source licenses. Reads [AboutBloc] from the
/// context.
class AboutPage extends StatelessWidget {
  const AboutPage({
    super.key,
    required this.onBack,
    required this.onOpenLicenses,
    required this.onOpenLinkedIn,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenLicenses;

  /// Opens the developer's LinkedIn; reports whether it could be opened.
  final Future<bool> Function() onOpenLinkedIn;

  Future<void> _openLinkedIn(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AboutStrings.of(context).cannotOpen;
    if (!await onOpenLinkedIn()) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AboutStrings.of(context);
    final c = context.colors;
    final info = context.watch<AboutBloc>().state.info;
    final version = info?.version ?? AboutStrings.unavailable;
    final build = info?.build ?? AboutStrings.unavailable;
    return Scaffold(
      appBar: AppTopBar(title: s.title, showBack: true, onBack: onBack),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.x2l,
        ),
        children: [
          Column(
            children: [
              Container(
                width: AppSizes.heroIcon,
                height: AppSizes.heroIcon,
                padding: EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: AppRadius.brXl,
                ),
                child: SvgPicture.asset(
                  AppVectors.spectraMark,
                  excludeFromSemantics: true,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                AboutStrings.appName,
                style: AppTypography.title.copyWith(color: c.primary),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                s.versionLine(version),
                key: const ValueKey('about-version-line'),
                style: AppTypography.caption.copyWith(color: c.textPrimary),
              ),
              Text(
                s.buildLine(build),
                key: const ValueKey('about-build-line'),
                style: AppTypography.caption.copyWith(color: c.textMuted),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.description,
                  style: AppTypography.body.copyWith(color: c.textPrimary),
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  s.privacyNote,
                  style: AppTypography.body.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          AppInfoRows(
            rows: [
              AppInfoRow(s.versionLabel, version),
              AppInfoRow(s.buildLabel, build),
              AppInfoRow(s.dataLabel, s.dataValue),
              AppInfoRow(s.serverLabel, s.serverValue),
              AppInfoRow(s.developerLabel, Contact.owner),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          SectionOverline(s.contactSection),
          SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Semantics(
              link: true,
              label: '${s.linkedIn}, ${AboutStrings.linkedInHandle}',
              onTap: () => _openLinkedIn(context),
              excludeSemantics: true,
              child: AppListTile(
                key: const ValueKey('about-linkedin'),
                leading: const AppIconBox(icon: Icons.link),
                title: s.linkedIn,
                subtitle: AboutStrings.linkedInHandle,
                trailing: Icon(Icons.open_in_new, color: c.textMuted),
                onTap: () => _openLinkedIn(context),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child: AppListTile(
              key: const ValueKey('about-licenses'),
              leading: const AppIconBox(icon: Icons.description_outlined),
              title: s.licenses,
              trailing: Icon(Icons.chevron_right, color: c.textMuted),
              onTap: onOpenLicenses,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_button.dart';
import 'app_icon_box.dart';

/// Asks, in the app's own words, before the system shows its permission
/// prompt. Knows nothing about permissions: the caller passes the texts.
///
/// Resolves to `true` for allow, `false` for not now and `null` when
/// dismissed (the caller treats it as not now).
Future<bool?> showAppPermissionDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String body,
  required String allowLabel,
  required String notNowLabel,
}) => showDialog<bool>(
  context: context,
  builder: (_) => AppPermissionDialog(
    icon: icon,
    title: title,
    body: body,
    allowLabel: allowLabel,
    notNowLabel: notNowLabel,
  ),
);

/// The content of [showAppPermissionDialog].
class AppPermissionDialog extends StatelessWidget {
  const AppPermissionDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.allowLabel,
    required this.notNowLabel,
  });

  final IconData icon;
  final String title;
  final String body;
  final String allowLabel;
  final String notNowLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Dialog(
      backgroundColor: c.raised,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.all(AppSpacing.x2l),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.brXl),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: title,
        explicitChildNodes: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.x2l,
            AppSpacing.x3l,
            AppSpacing.x2l,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ExcludeSemantics(
                  child: AppIconBox(
                    icon: icon,
                    circle: true,
                    solid: true,
                    size: AppSizes.avatarXl,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.heading.copyWith(color: c.textPrimary),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
              SizedBox(height: AppSpacing.x2l),
              AppButton(
                label: allowLabel,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              SizedBox(height: AppSpacing.xs),
              AppButton(
                label: notNowLabel,
                variant: AppButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

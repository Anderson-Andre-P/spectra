import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../device_strings.dart';

/// The phone at a glance on the primary colour: its name, the line that
/// identifies it and a few chips (Android, API, RAM).
class DeviceHeroCard extends StatelessWidget {
  const DeviceHeroCard({
    super.key,
    required this.name,
    required this.details,
    required this.chips,
  });

  final String name;
  final String details;
  final List<String> chips;

  static const _chipFill = .16;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: c.primary,
          borderRadius: AppRadius.brLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.yourDevice.toUpperCase(),
              style: AppTypography.overline.copyWith(color: c.onPrimary),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(name, style: AppTypography.title.copyWith(color: c.onPrimary)),
            SizedBox(height: AppSpacing.xxs),
            Text(
              details,
              style: AppTypography.caption.copyWith(color: c.onPrimary),
            ),
            if (chips.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final chip in chips)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.onPrimary.withValues(alpha: _chipFill),
                        borderRadius: AppRadius.brFull,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          chip,
                          style: AppTypography.captionBold.copyWith(
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

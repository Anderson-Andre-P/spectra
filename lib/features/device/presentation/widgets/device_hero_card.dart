import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../device_strings.dart';

/// The phone at a glance on the primary colour, as the Home's frame 30
/// draws it: "SEU APARELHO", the phone's name and the line that identifies
/// it.
class DeviceHeroCard extends StatelessWidget {
  const DeviceHeroCard({super.key, required this.name, required this.details});

  final String name;
  final String details;

  /// The name and the details are white at 92%; the label stays solid.
  static const _textAlpha = .92;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    final soft = c.onPrimary.withValues(alpha: _textAlpha);
    final gap = SizedBox(height: AppSpacing.xsPlus);
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.lgPlus),
        decoration: BoxDecoration(
          color: c.primary,
          borderRadius: AppRadius.brLgPlus,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.yourDevice.toUpperCase(),
              style: AppTypography.heroLabel.copyWith(color: c.onPrimary),
            ),
            gap,
            Text(name, style: AppTypography.heroModel.copyWith(color: soft)),
            gap,
            Text(details, style: AppTypography.homeLine.copyWith(color: soft)),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_illustration.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';

/// The top card of the device tab: a drawing of the phone, and beside it
/// the [overline], the [name] (the model), the [subtitle] (maker and
/// codename) and a chip per entry of [chips].
class DevicePhoneCard extends StatelessWidget {
  const DevicePhoneCard({
    super.key,
    required this.overline,
    required this.name,
    required this.subtitle,
    this.chips = const [],
  });

  final String overline;
  final String name;
  final String subtitle;
  final List<String> chips;

  static const frameKey = ValueKey('device-phone-card-frame');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      radius: AppRadius.brX2l,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lgPlus,
      ),
      child: Row(
        children: [
          DecoratedBox(
            key: frameKey,
            decoration: BoxDecoration(
              color: c.textPrimary,
              borderRadius: AppRadius.brLgPlus,
            ),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppIllustration.phoneTop,
                      AppIllustration.phoneBottom,
                    ],
                  ),
                  borderRadius: AppRadius.brMd,
                ),
                child: SizedBox(
                  width: AppSizes.phoneIllustrationWidth,
                  height: AppSizes.phoneIllustrationHeight,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.lgPlus),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  overline.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(
                    color: c.textMuted,
                    letterSpacing: 1.4,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                // One line that shrinks to fit: a long model name such as
                // `sdk_gphone64_arm64` has no place to break.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    name,
                    maxLines: 1,
                    style: AppTypography.display.copyWith(color: c.textPrimary),
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(color: c.textSecondary),
                ),
                if (chips.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.sm),
                  AppChipWrap(
                    chips: [for (final t in chips) AppChip(label: t)],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

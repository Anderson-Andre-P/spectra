import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/section_overline.dart';

/// One axis row of [TestAxesCard].
@immutable
class TestAxis {
  const TestAxis({
    required this.name,
    required this.value,
    required this.share,
    required this.accent,
  });

  final String name;

  /// The reading, formatted ("0,1 m/s²").
  final String value;

  /// How full the bar is, 0..1.
  final double share;
  final AppAccent accent;
}

/// The "Eixos" card of the accelerometer test: a name, a bar and the
/// reading for each axis.
class TestAxesCard extends StatelessWidget {
  const TestAxesCard({super.key, required this.title, required this.axes});

  final String title;
  final List<TestAxis> axes;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionOverline(title),
          for (final axis in axes) ...[
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                SizedBox(
                  width: AppTestSizes.axisName,
                  child: Text(
                    axis.name,
                    style: AppTestText.detectState.copyWith(
                      color: c.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.smPlus),
                Expanded(
                  child: AppProgressBar(
                    value: axis.share.clamp(0.0, 1.0),
                    color: c.accent(axis.accent),
                  ),
                ),
                SizedBox(width: AppSpacing.smPlus),
                SizedBox(
                  width: AppTestSizes.axisValue,
                  child: Text(
                    axis.value,
                    textAlign: TextAlign.end,
                    style: AppTestText.detectState.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_interactive.dart';

/// The hero of the tests list: the overline, how many tests passed, a
/// progress bar over the available ones and the "Testar tudo" button, on
/// the blue gradient of the hero cards. A `null` [onRunAll] hides the
/// button (no test can run).
class TestsSummaryHero extends StatelessWidget {
  const TestsSummaryHero({
    super.key,
    required this.overline,
    required this.headline,
    required this.progress,
    required this.runAllLabel,
    this.detail,
    this.onRunAll,
  });

  static const progressKey = ValueKey('tests-summary-progress');
  static const runAllKey = ValueKey('tests-summary-run-all');

  final String overline;
  final String headline;

  /// 0..1 of the available tests that passed.
  final double progress;
  final String runAllLabel;

  /// Failures and the last run; nothing when `null`.
  final String? detail;
  final VoidCallback? onRunAll;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final onRunAll = this.onRunAll;
    const tone = AppHeroTone.blue;
    return Container(
      padding: AppSpacing.hero,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brX3l,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tone.start, tone.end],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  overline.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(
                    color: AppHeroInk.muted,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  headline,
                  style: AppTestText.summary.copyWith(color: AppHeroInk.strong),
                ),
                SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadius.brXs,
                  child: Stack(
                    children: [
                      Container(
                        height: AppTestSizes.progressTrack,
                        color: AppHeroInk.ringTrack,
                      ),
                      FractionallySizedBox(
                        key: progressKey,
                        widthFactor: progress.clamp(0.0, 1.0),
                        child: Container(
                          height: AppTestSizes.progressTrack,
                          color: AppHeroInk.strong,
                        ),
                      ),
                    ],
                  ),
                ),
                if (detail != null) ...[
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    detail,
                    style: AppTypography.heroDetail.copyWith(
                      color: AppHeroInk.detail,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onRunAll != null) ...[
            SizedBox(width: AppSpacing.md),
            Flexible(
              flex: 2,
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  child: AppInteractive(
                    key: runAllKey,
                    onTap: onRunAll,
                    borderRadius: BorderRadius.circular(
                      AppTestSizes.runAllRadius,
                    ),
                    surface: (state) => (
                      color: AppHeroInk.strong.withValues(
                        alpha: state.pressed ? .85 : 1,
                      ),
                      border: null,
                      shadows: const <BoxShadow>[],
                    ),
                    builder: (context, _) => ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: AppTestSizes.runAllHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.lgPlus,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            runAllLabel,
                            textAlign: TextAlign.center,
                            style: AppTestText.button.copyWith(
                              color: tone.start,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

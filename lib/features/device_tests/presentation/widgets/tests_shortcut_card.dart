import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../application/tests_list_bloc.dart';
import '../device_tests_strings.dart';

/// The Home shortcut to the tests (component "Atalho de testes"): a card
/// tinted and outlined in primary with how many tests passed, a progress bar
/// and a "Testar tudo" pill. The whole card opens the tests. Reads
/// [TestsListBloc]; before the counts are read it shows the title and the
/// description alone.
class TestsShortcutCard extends StatelessWidget {
  const TestsShortcutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  static const outlineKey = ValueKey('tests-shortcut-outline');
  static const progressKey = ValueKey('tests-shortcut-progress');

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    final summary = context.select(
      (TestsListBloc bloc) => bloc.state.overview?.summary,
    );
    final share = summary == null || summary.available == 0
        ? null
        : summary.passed / summary.available;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AppInteractive(
          onTap: onTap,
          borderRadius: AppRadius.brX2l,
          surface: (state) => (
            color: state.pressed
                ? Color.alphaBlend(
                    c.primary.withValues(alpha: AppOpacity.pressedTint),
                    c.primarySubtle,
                  )
                : c.primarySubtle,
            border: c.primary.withValues(alpha: .2),
            shadows: const <BoxShadow>[],
          ),
          builder: (context, _) => Padding(
            key: outlineKey,
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.shortcutOverline.toUpperCase(),
                        style: AppTypography.tileLabel.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        summary == null
                            ? s.shortcutTitle
                            : s.summaryHeadline(
                                summary.passed,
                                summary.available,
                              ),
                        style: AppTestText.shortcutHeadline.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      if (share == null)
                        Text(
                          s.shortcutDescription,
                          style: AppTypography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        )
                      else
                        ClipRRect(
                          borderRadius: AppRadius.brXs,
                          child: Stack(
                            children: [
                              Container(
                                height: AppTestSizes.progressTrack,
                                color: c.primary.withValues(alpha: .14),
                              ),
                              FractionallySizedBox(
                                key: progressKey,
                                widthFactor: share.clamp(0.0, 1.0),
                                child: Container(
                                  height: AppTestSizes.progressTrack,
                                  color: c.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.lg),
                Flexible(
                  flex: 2,
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(
                          AppTestSizes.runAllRadius,
                        ),
                      ),
                      child: ConstrainedBox(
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
                              s.testAll,
                              textAlign: TextAlign.center,
                              style: AppTestText.button.copyWith(
                                color: c.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

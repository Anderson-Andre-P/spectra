import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_interactive.dart';

/// Android's own minimum for a touch target, a little over the app's 44.
const _androidTarget = Size.square(48);

/// Top of a test screen (component "Cabeçalho de teste"): a round back
/// button (an arrow), the test's name and the "Pular" pill. A `null` [onSkip] hides
/// the pill, as the result frames (53, 54) do.
class TestHeader extends StatelessWidget {
  const TestHeader({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.onClose,
    required this.skipLabel,
    this.onSkip,
  });

  static const closeKey = ValueKey('test-header-close');

  final String title;

  /// What a screen reader says for the close button.
  final String closeLabel;
  final VoidCallback onClose;
  final String skipLabel;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final onSkip = this.onSkip;
    return ColoredBox(
      color: c.screen,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.testHeader),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            children: [
              Tooltip(
                key: closeKey,
                message: closeLabel,
                excludeFromSemantics: true,
                child: MergeSemantics(
                  child: Semantics(
                    button: true,
                    label: closeLabel,
                    child: AppTapTarget(
                      minSize: _androidTarget,
                      child: AppInteractive(
                        onTap: onClose,
                        borderRadius: AppRadius.brFull,
                        surface: (state) => (
                          color: state.pressed ? c.sunken : c.card,
                          border: c.border,
                          shadows: const <BoxShadow>[],
                        ),
                        builder: (context, _) => SizedBox.square(
                          dimension: AppSizes.testHeaderButton,
                          child: Icon(
                            Icons.arrow_back,
                            size: AppSizes.iconTopBar,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
              if (onSkip != null) ...[
                SizedBox(width: AppSpacing.md),
                MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: AppTapTarget(
                      minSize: _androidTarget,
                      child: AppInteractive(
                        onTap: onSkip,
                        borderRadius: AppRadius.brFull,
                        surface: (state) => (
                          color: state.pressed
                              ? Color.alphaBlend(
                                  c.primary.withValues(
                                    alpha: AppOpacity.pressedTint,
                                  ),
                                  c.primarySubtle,
                                )
                              : c.primarySubtle,
                          border: null,
                          shadows: const <BoxShadow>[],
                        ),
                        builder: (context, _) => ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: AppSizes.testHeaderButton,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.mdPlus,
                            ),
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Text(
                                skipLabel,
                                maxLines: 1,
                                style: AppTypography.rowTitle.copyWith(
                                  color: c.primaryForeground,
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
        ),
      ),
    );
  }
}

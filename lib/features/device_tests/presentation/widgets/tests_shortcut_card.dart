import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../application/tests_list_bloc.dart';
import '../device_tests_strings.dart';

/// The Home shortcut to the tests (frame 37, component "Atalho de
/// testes"): a card outlined in primary with how many tests passed. Reads
/// [TestsListBloc]; before the counts are read it shows the description
/// alone.
class TestsShortcutCard extends StatelessWidget {
  const TestsShortcutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  static const outlineKey = ValueKey('tests-shortcut-outline');

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    final summary = context.select(
      (TestsListBloc bloc) => bloc.state.overview?.summary,
    );
    final subtitle = summary == null
        ? s.shortcutDescription
        : s.shortcutSubtitle(summary.passed, summary.available);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AppInteractive(
          onTap: onTap,
          borderRadius: AppRadius.brLg,
          surface: (state) => (
            color: state.pressed ? c.sunken : c.card,
            border: null,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, _) => Container(
            key: outlineKey,
            // The 2 outline sits outside the 16 padding, as in the frame.
            decoration: BoxDecoration(
              borderRadius: AppRadius.brLg,
              border: Border.all(
                color: c.primary,
                width: AppSizes.testShortcutBorder,
              ),
            ),
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                AppIconBox(
                  icon: Icons.touch_app,
                  iconSize: AppSizes.testShortcutGlyph,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.shortcutTitle,
                        style: AppTypography.testShortcutTitle.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Icon(
                  Icons.chevron_right,
                  size: AppSizes.testShortcutChevron,
                  color: c.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

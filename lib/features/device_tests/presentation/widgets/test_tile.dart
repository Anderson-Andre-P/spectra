import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';

/// What the pill of a test tile says.
enum TestBadge { passed, failed, notTested, unavailable }

/// A tile of the tests list (component "Cartão de teste"): the test's name
/// over its status pill. A `null` [onTap] is an unavailable test: the tile
/// fades and cannot be opened.
class TestTile extends StatelessWidget {
  const TestTile({
    super.key,
    required this.title,
    required this.badge,
    required this.badgeLabel,
    this.semanticsHint,
    this.onTap,
  });

  final String title;
  final TestBadge badge;
  final String badgeLabel;

  /// Read after the name and status ("Hoje, 14:32").
  final String? semanticsHint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    final radius = BorderRadius.circular(AppTestSizes.tileRadius);
    final hint = semanticsHint;
    final tile = AppInteractive(
      onTap: onTap,
      borderRadius: radius,
      surface: (state) => (
        color: state.pressed ? c.sunken : c.card,
        border: c.border,
        shadows: const <BoxShadow>[],
      ),
      builder: (context, _) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppTestSizes.tileHeight),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.mdPlus),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTestText.tileName.copyWith(color: c.textPrimary),
              ),
              SizedBox(height: AppSpacing.smPlus),
              AppStatusPill(
                label: badgeLabel,
                tone: switch (badge) {
                  TestBadge.passed => AppTone.success,
                  TestBadge.failed => AppTone.danger,
                  TestBadge.notTested => AppTone.primary,
                  TestBadge.unavailable => AppTone.neutral,
                },
              ),
            ],
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: enabled,
        enabled: enabled,
        hint: hint,
        child: enabled
            ? tile
            : Opacity(opacity: AppOpacity.disabledRow, child: tile),
      ),
    );
  }
}

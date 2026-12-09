import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';

/// What the badge at the end of a test row says.
enum TestBadge { passed, failed, notTested, unavailable }

/// The pill at the end of a test row (frame 36): "Passou" in success,
/// "Falhou" in danger, "Não testado" and "Indisponível" as muted text on
/// the border fill.
class TestResultBadge extends StatelessWidget {
  const TestResultBadge({super.key, required this.badge, required this.label});

  final TestBadge badge;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (badge) {
      TestBadge.passed => (c.successSubtle, c.success),
      TestBadge.failed => (c.dangerSubtle, c.danger),
      TestBadge.notTested || TestBadge.unavailable => (c.border, c.textMuted),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.brFull),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxsPlus,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.microBold.copyWith(color: fg),
        ),
      ),
    );
  }
}

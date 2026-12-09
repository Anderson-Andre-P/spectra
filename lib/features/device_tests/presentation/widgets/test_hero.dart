import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_icon_box.dart';

/// The middle of a running test (frames 41–51): a 140 round icon in the
/// test's [tone] (tinted, or [solid] with a white glyph), its state as a
/// title and an optional [caption] under it.
class TestHero extends StatelessWidget {
  const TestHero({
    super.key,
    required this.icon,
    required this.tone,
    this.solid = false,
    required this.title,
    this.caption,
  });

  final IconData icon;
  final AppTone tone;
  final bool solid;
  final String title;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final caption = this.caption;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: AppIconBox(
            icon: icon,
            tone: tone,
            solid: solid,
            circle: true,
            size: AppSizes.testHero,
            iconSize: AppSizes.testHeroIcon,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Semantics(
          liveRegion: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.heading.copyWith(color: c.textPrimary),
          ),
        ),
        if (caption != null) ...[
          SizedBox(height: AppSpacing.lg),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: c.textMuted),
          ),
        ],
      ],
    );
  }
}

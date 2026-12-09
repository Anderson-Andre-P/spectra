import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';
import 'app_tone.dart';

export 'app_tone.dart';

/// Rounded square holding an icon on the subtle colour of its [tone] —
/// the leading of list rows and menu cards. [circle] for hero icons;
/// [solid] for a badge filled with the tone and a white icon (stat cards,
/// permission notices).
class AppIconBox extends StatelessWidget {
  const AppIconBox({
    super.key,
    required this.icon,
    this.tone = AppTone.primary,
    this.size,
    this.circle = false,
    this.solid = false,
    this.borderRadius,
    this.iconSize,
  });

  final IconData icon;
  final AppTone tone;
  final double? size;
  final bool circle;
  final bool solid;

  /// Corners of the square box; [AppRadius.brMd] when `null`. Ignored for
  /// a [circle].
  final BorderRadius? borderRadius;

  /// The glyph's size; half the box when `null`.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final size = this.size ?? AppSizes.iconBox;
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: solid ? c.toneSolid(tone) : c.toneBackground(tone),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : borderRadius ?? AppRadius.brMd,
      ),
      child: Icon(
        icon,
        size: iconSize ?? size * .5,
        color: solid ? c.onPrimary : c.toneForeground(tone),
      ),
    );
  }
}

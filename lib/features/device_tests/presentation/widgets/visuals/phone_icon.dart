import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_test_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// A phone drawn as a dark body with a lighter screen; the screen is blue
/// while [selected] (the rotation test's current pose).
class PhoneIcon extends StatelessWidget {
  const PhoneIcon({
    super.key,
    required this.width,
    required this.height,
    this.selected = false,
  });

  final double width;
  final double height;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(AppTestSizes.proximityPhoneInset),
      decoration: BoxDecoration(
        color: c.textPrimary,
        borderRadius: BorderRadius.circular(AppTestSizes.phoneRadius),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? c.accent(AppAccent.blue) : c.track,
          borderRadius: BorderRadius.circular(AppTestSizes.phoneScreenRadius),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// The on/off track and knob. Purely visual: whoever holds it (a row, see
/// `AppSwitchTile`) owns the tap and the semantics.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: AppDurations.toggle,
      width: AppSizes.switchWidth,
      height: AppSizes.switchHeight,
      padding: EdgeInsets.all(AppSizes.switchInset),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: value ? c.primary : c.textMuted,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Container(
        width: AppSizes.switchKnob,
        height: AppSizes.switchKnob,
        decoration: BoxDecoration(color: c.onPrimary, shape: BoxShape.circle),
      ),
    );
  }
}

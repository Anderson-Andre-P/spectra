import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// Stage of the haptics test: one pill per intensity, wrapped from the start edge,
/// the [selected] one filled violet. Tapping a pill calls [onSelected] with
/// its index (pills are plain when it is `null`).
class HapticPillsVisual extends StatelessWidget {
  const HapticPillsVisual({
    super.key,
    required this.labels,
    required this.selected,
    this.onSelected,
  });

  final List<String> labels;
  final int? selected;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      alignment: WrapAlignment.start,
      spacing: AppStageSizes.hapticGap,
      runSpacing: AppStageSizes.hapticGap,
      children: [
        for (final (i, label) in labels.indexed)
          Semantics(
            button: onSelected != null,
            selected: i == selected,
            label: label,
            excludeSemantics: true,
            onTap: onSelected == null ? null : () => onSelected!(i),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSelected == null ? null : () => onSelected!(i),
              child: AnimatedContainer(
                duration: AppDurations.toggle,
                height: AppStageSizes.hapticHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: AppStageSizes.hapticPadding,
                ),
                decoration: BoxDecoration(
                  color: i == selected ? c.accents.violet.solid : c.track,
                  borderRadius: BorderRadius.circular(
                    AppStageSizes.hapticRadius,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: AppStageText.hapticPill.copyWith(
                      color: i == selected
                          ? AppStageInk.onFrame
                          : c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

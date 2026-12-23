import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_stage_tokens.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/theme/theme_context.dart';

/// The three poses of the screen rotation test, in the order they are drawn.
enum RotationPose { portrait, landscape, reversePortrait }

/// Stage of the screen rotation test: three phone silhouettes (portrait,
/// landscape, portrait upside down) with the [current] one's screen blue.
class RotationPosesVisual extends StatelessWidget {
  const RotationPosesVisual({
    super.key,
    required this.current,
    required this.semanticsLabel,
  });

  final RotationPose? current;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final short = AppStageSizes.poseShort;
    final long = AppStageSizes.poseLong;
    Widget phone(RotationPose pose, double w, double h) => Container(
      width: w,
      height: h,
      padding: EdgeInsets.all(AppStageSizes.poseInset),
      decoration: BoxDecoration(
        color: c.textPrimary,
        borderRadius: BorderRadius.circular(AppStageSizes.poseRadius),
      ),
      child: AnimatedContainer(
        duration: AppDurations.toggle,
        decoration: BoxDecoration(
          color: pose == current ? c.accents.blue.solid : c.track,
          borderRadius: BorderRadius.circular(AppStageSizes.poseScreenRadius),
        ),
      ),
    );
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: AppStageSizes.posesWidth,
        height: AppStageSizes.posesHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            phone(RotationPose.portrait, short, long),
            phone(RotationPose.landscape, long, short),
            phone(RotationPose.reversePortrait, short, long),
          ],
        ),
      ),
    );
  }
}

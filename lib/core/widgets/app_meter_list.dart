import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';
import 'app_progress_bar.dart';

/// One row of [AppMeterList].
class AppMeter {
  const AppMeter({
    required this.label,
    required this.reading,
    required this.progress,
  });

  final String label;

  /// The value shown in mono at the end ("2,91 GHz").
  final String reading;

  /// 0 to 1.
  final double progress;
}

/// A card of meters: a label and a mono reading above a progress bar, one
/// per row (the cores of a processor).
class AppMeterList extends StatelessWidget {
  const AppMeterList({super.key, required this.meters});

  final List<AppMeter> meters;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < meters.length; i++) ...[
            if (i > 0) SizedBox(height: AppSpacing.md),
            MergeSemantics(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          meters[i].label,
                          style: AppTypography.caption.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        meters[i].reading,
                        style: AppTypography.monoBold.copyWith(
                          color: c.primaryForeground,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs),
                  AppProgressBar(value: meters[i].progress),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

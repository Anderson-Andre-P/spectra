import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// Stat cards side by side with equal width and height, whatever the text
/// scale. A single child keeps its half of the row.
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.md),
          Expanded(
            child: i < children.length ? children[i] : const SizedBox.shrink(),
          ),
        ],
      ],
    ),
  );
}

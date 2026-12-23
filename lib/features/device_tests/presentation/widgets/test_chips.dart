import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_chip.dart';

/// A wrapping row of small read-only chips under a stage card (the
/// charger's state and readings).
class TestChips extends StatelessWidget {
  const TestChips({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [for (final label in labels) AppChip(label: label)],
  );
}

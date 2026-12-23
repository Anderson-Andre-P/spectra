import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// A hairline between the rows of a card.
class AppRowDivider extends StatelessWidget {
  const AppRowDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.hairline,
    width: double.infinity,
    child: ColoredBox(color: context.colors.divider),
  );
}

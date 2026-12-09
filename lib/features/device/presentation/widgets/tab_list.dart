import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// A scrolling tab body: [children] spaced like the other screens.
class TabList extends StatelessWidget {
  const TabList(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.md,
      AppSpacing.xl,
      AppSpacing.x2l,
    ),
    itemCount: children.length,
    separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
    itemBuilder: (_, i) => children[i],
  );
}

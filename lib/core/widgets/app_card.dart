import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Every content surface is a card: radius `lg`, 1px border, subtle shadow
/// (light mode only).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.radius,
  });

  final Widget child;

  /// Defaults to [AppSpacing.lg] all round.
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  /// Defaults to [AppRadius.brLg].
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = this.radius ?? AppRadius.brLg;
    final body = Padding(
      padding: padding ?? EdgeInsets.all(AppSpacing.lg),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: context.shadows.elev1,
      ),
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? body : InkWell(onTap: onTap, child: body),
      ),
    );
  }
}

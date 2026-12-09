import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_interactive.dart';

/// Look of a button at the bottom of a test screen (frames 38–54).
enum TestActionStyle {
  /// Solid blue with white text: "Passou", "Próximo teste".
  primary,

  /// Blue outline: "Repetir".
  outline,

  /// Danger outline: "Falhou".
  danger,
}

/// One button of the bottom bar of a test screen: 52 tall, a 24 glyph
/// before a 15 bold label, 14 corners.
class TestActionButton extends StatelessWidget {
  const TestActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final TestActionStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (
      Color fill,
      Color pressedFill,
      Color fg,
      Color? border,
    ) = switch (style) {
      TestActionStyle.primary => (c.primary, c.primaryHover, c.onPrimary, null),
      TestActionStyle.outline => (
        Colors.transparent,
        c.primarySubtle,
        c.primaryForeground,
        c.primary,
      ),
      TestActionStyle.danger => (
        Colors.transparent,
        c.dangerSubtle,
        c.danger,
        c.danger,
      ),
    };
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AppInteractive(
          onTap: onPressed,
          borderRadius: AppRadius.brMdPlus,
          surface: (state) => (
            color: state.pressed ? pressedFill : fill,
            border: null,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, _) => DecoratedBox(
            // The 1.5 outline is drawn inside the button, as in the frame.
            decoration: BoxDecoration(
              borderRadius: AppRadius.brMdPlus,
              border: border == null
                  ? null
                  : Border.all(color: border, width: AppSizes.testActionBorder),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: AppSizes.buttonLg),
              child: Padding(
                // The frame pads 18 but centres its content, so a long label
                // ("Próximo teste") eats into the padding instead of
                // wrapping; 12 keeps it on one line at the frame's width.
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: AppSizes.testActionIcon, color: fg),
                    SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTypography.testAction.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bar the buttons sit on: the screen colour, 12 above and below, the
/// 24 margin at the sides and 12 between the buttons, each taking an equal
/// share of the width.
class TestActionBar extends StatelessWidget {
  const TestActionBar({super.key, required this.buttons});

  static const barKey = ValueKey('test-action-bar');

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: barKey,
    color: context.colors.screen,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.x2l,
        vertical: AppSpacing.md,
      ),
      // Equal heights: when large text wraps one label, its neighbour grows
      // with it instead of leaving the bottoms uneven.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, button) in buttons.indexed) ...[
              if (i > 0) SizedBox(width: AppSpacing.md),
              Expanded(child: button),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The bottom of a running test (component "Ações de teste"). A confirm
/// test asks its [question] above "Falhou" and "Passou"; an auto test
/// offers "Falhou" and "Repetir". "Falhou" is always first, in danger.
class TestActions extends StatelessWidget {
  const TestActions.confirm({
    super.key,
    required String this.question,
    required this.failedLabel,
    required String passedLabel,
    required this.onFailed,
    required VoidCallback onPassed,
  }) : _label = passedLabel,
       _onAction = onPassed,
       _auto = false;

  const TestActions.auto({
    super.key,
    required this.failedLabel,
    required String repeatLabel,
    required this.onFailed,
    required VoidCallback onRepeat,
  }) : question = null,
       _label = repeatLabel,
       _onAction = onRepeat,
       _auto = true;

  /// Asked above the buttons of a confirm test.
  final String? question;
  final String failedLabel;
  final VoidCallback onFailed;

  /// "Passou" (confirm) or "Repetir" (auto) and what it does.
  final String _label;
  final VoidCallback _onAction;
  final bool _auto;

  @override
  Widget build(BuildContext context) {
    final question = this.question;
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
            child: Text(
              question,
              textAlign: TextAlign.center,
              style: AppTypography.rowTitle.copyWith(color: c.textPrimary),
            ),
          ),
        TestActionBar(
          buttons: [
            TestActionButton(
              label: failedLabel,
              icon: Icons.close,
              style: TestActionStyle.danger,
              onPressed: onFailed,
            ),
            _auto
                ? TestActionButton(
                    label: _label,
                    icon: Icons.sync,
                    style: TestActionStyle.outline,
                    onPressed: _onAction,
                  )
                : TestActionButton(
                    label: _label,
                    icon: Icons.check,
                    style: TestActionStyle.primary,
                    onPressed: _onAction,
                  ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../application/test_session_bloc.dart';
import '../device_tests_strings.dart';

/// Look of a button of a test screen (the redesign's "btn").
enum TestActionStyle {
  /// Solid blue with white text: the main action ("Tocar tom"),
  /// "Próximo teste".
  primary,

  /// The tinted blue of the positive answer ("Passou") and of "Repetir".
  tint,

  /// The tinted red of the negative answer ("Falhou").
  danger,

  /// The white card with a border: "Pular".
  secondary,
}

/// One button of a test screen: 52 tall, 14 corners, a 14 bold label.
class TestActionButton extends StatelessWidget {
  const TestActionButton({
    super.key,
    required this.label,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final TestActionStyle style;

  /// `null` disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null;
    final (
      Color fill,
      Color pressedFill,
      Color fg,
      Color? border,
    ) = switch (style) {
      TestActionStyle.primary => (c.primary, c.primaryHover, c.onPrimary, null),
      TestActionStyle.tint => (
        c.primarySubtle,
        Color.alphaBlend(
          c.primary.withValues(alpha: AppOpacity.pressedTint),
          c.primarySubtle,
        ),
        c.primaryForeground,
        null,
      ),
      TestActionStyle.danger => (
        c.dangerSubtle,
        Color.alphaBlend(
          c.danger.withValues(alpha: AppOpacity.pressedTint),
          c.dangerSubtle,
        ),
        c.danger,
        null,
      ),
      TestActionStyle.secondary => (c.card, c.sunken, c.textPrimary, c.border),
    };
    final radius = BorderRadius.circular(AppTestSizes.buttonRadius);
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: AppInteractive(
          onTap: onPressed,
          borderRadius: radius,
          surface: (state) => (
            color: !enabled
                ? c.sunken
                : state.pressed
                ? pressedFill
                : fill,
            border: border,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, _) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppTestSizes.button),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Center(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTestText.button.copyWith(
                    color: enabled ? fg : c.textDisabled,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of buttons sharing the width, [AppTestSizes.buttonGap] apart and of
/// equal height (large text wraps one label, its neighbour grows with it).
class TestActionRow extends StatelessWidget {
  const TestActionRow({super.key, required this.buttons});

  static const rowKey = ValueKey('test-action-row');

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    key: rowKey,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, button) in buttons.indexed) ...[
          if (i > 0) SizedBox(width: AppTestSizes.buttonGap),
          Expanded(child: button),
        ],
      ],
    ),
  );
}

/// The bottom of a running test, under its stage card. A confirm test asks
/// its [question] above "Passou" and "Falhou"; an auto test offers
/// "Repetir" and "Falhou". The positive answer comes first, as in the
/// design; [lead] (the test's own main button, "Tocar tom") sits above.
class TestActions extends StatelessWidget {
  const TestActions.confirm({
    super.key,
    required String this.question,
    required this.failedLabel,
    required String passedLabel,
    required this.onFailed,
    required VoidCallback onPassed,
    this.lead,
  }) : _label = passedLabel,
       _onAction = onPassed;

  const TestActions.auto({
    super.key,
    required this.failedLabel,
    required String repeatLabel,
    required this.onFailed,
    required VoidCallback onRepeat,
    this.lead,
  }) : question = null,
       _label = repeatLabel,
       _onAction = onRepeat;

  /// Asked above the buttons of a confirm test.
  final String? question;
  final String failedLabel;
  final VoidCallback onFailed;

  /// A button above the question (the test's own action).
  final Widget? lead;

  /// "Passou" (confirm) or "Repetir" (auto) and what it does.
  final String _label;
  final VoidCallback _onAction;

  @override
  Widget build(BuildContext context) {
    final question = this.question;
    final lead = this.lead;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lead != null) ...[lead, SizedBox(height: AppSpacing.md)],
        if (question != null) ...[
          Text(
            question,
            textAlign: TextAlign.start,
            style: AppTestText.question.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          SizedBox(height: AppSpacing.md),
        ],
        TestActionRow(
          buttons: [
            TestActionButton(
              label: _label,
              style: TestActionStyle.tint,
              onPressed: _onAction,
            ),
            TestActionButton(
              label: failedLabel,
              style: TestActionStyle.danger,
              onPressed: onFailed,
            ),
          ],
        ),
      ],
    );
  }
}

/// The outlined "Pular teste" button the design puts under the actions of the
/// tests that pass by themselves (proximity, light, volume, power, charging,
/// rotation), next to the header's "Pular". Reads the [TestSessionBloc]
/// above it.
class TestSkipButton extends StatelessWidget {
  const TestSkipButton({super.key});

  static const buttonKey = ValueKey('test-skip-button');

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: AppSpacing.md),
    child: TestActionButton(
      key: buttonKey,
      label: DeviceTestsStrings.of(context).skipTest,
      style: TestActionStyle.secondary,
      onPressed: () => context.read<TestSessionBloc>().add(const TestSkipped()),
    ),
  );
}

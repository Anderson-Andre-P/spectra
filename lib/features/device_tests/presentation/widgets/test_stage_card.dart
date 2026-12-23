import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';

/// The "Teste" card every test screen opens with: the test's own [visual]
/// in a band at least [visualHeight] tall, its state as a 20 bold [title] and the
/// [instruction] under it. The visual is decorative: a screen reader gets
/// the title (a live region, so a change is announced) and the instruction.
class TestStageCard extends StatelessWidget {
  const TestStageCard({
    super.key,
    required this.visual,
    this.visualHeight,
    required this.title,
    required this.instruction,
    this.decorative = true,
  });

  static const visualKey = ValueKey('test-stage-visual');

  final Widget visual;

  /// The height of the visual's band; `null` makes the card fill its
  /// parent and the band take the height the text leaves (the touch grid,
  /// the colour panel).
  final double? visualHeight;
  final String title;
  final String instruction;

  /// True when the visual only illustrates: a screen reader skips it. An
  /// interactive visual (the colour panel, the touch grid) sets it to false
  /// and carries its own semantics.
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final height = visualHeight;
    // A minimum when the height is given: large text grows the band
    // instead of overflowing it.
    final band = height == null
        ? SizedBox(key: visualKey, width: double.infinity, child: visual)
        : ConstrainedBox(
            key: visualKey,
            constraints: BoxConstraints(
              minHeight: height,
              minWidth: double.infinity,
            ),
            child: Center(child: visual),
          );
    return AppCard(
      radius: AppRadius.brX2l,
      padding: EdgeInsets.all(AppTestSizes.stagePadding),
      child: Column(
        mainAxisSize: height == null ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (height == null)
            Expanded(child: decorative ? ExcludeSemantics(child: band) : band)
          else
            decorative ? ExcludeSemantics(child: band) : band,
          SizedBox(height: AppTestSizes.stageGap),
          Semantics(
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTestText.state.copyWith(color: c.textPrimary),
            ),
          ),
          SizedBox(height: AppTestSizes.stageTextGap),
          Text(
            instruction,
            textAlign: TextAlign.center,
            style: AppTestText.instruction.copyWith(color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

/// One detection card of the proximity, light, volume and charging tests:
/// the [name] over "Detectado" / "Aguardando…", green once [detected].
class TestDetectCard extends StatelessWidget {
  const TestDetectCard({
    super.key,
    required this.name,
    required this.stateLabel,
    required this.detected,
  });

  final String name;
  final String stateLabel;
  final bool detected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final green = c.accents.emerald;
    final radius = BorderRadius.circular(AppTestSizes.detectRadius);
    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: EdgeInsets.all(AppTestSizes.detectPadding),
          decoration: BoxDecoration(
            color: detected ? green.tint : c.card,
            borderRadius: radius,
            border: Border.all(
              color: detected ? green.solid.withValues(alpha: .33) : c.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: AppTestText.detectName.copyWith(color: c.textPrimary),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                stateLabel,
                style: AppTestText.detectState.copyWith(
                  color: detected ? green.solid : c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [TestDetectCard]s side by side, sharing the width.
class TestDetectRow extends StatelessWidget {
  const TestDetectRow({super.key, required this.cards});

  final List<TestDetectCard> cards;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) SizedBox(width: AppTestSizes.buttonGap),
          Expanded(child: card),
        ],
      ],
    ),
  );
}

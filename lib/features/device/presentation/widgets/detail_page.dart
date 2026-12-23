import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_top_bar.dart';
import 'section_view.dart';

/// A detail screen: a top bar with back, then the reading of a section laid
/// out by [builder] as a scrolling column of cards.
class DetailPage<T> extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.title,
    required this.onBack,
    required this.builder,
  });

  final String title;
  final VoidCallback onBack;

  /// The cards of the screen, in order; the page spaces them.
  final List<Widget> Function(
    BuildContext context,
    T data,
    List<double> history,
  )
  builder;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      title: title,
      showBack: true,
      onBack: onBack,
      circleBack: true,
    ),
    body: SectionView<T>(
      builder: (context, data, history) {
        final cards = builder(context, data, history);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.x2l,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, card) in cards.indexed) ...[
                if (i > 0) SizedBox(height: AppSpacing.md),
                card,
              ],
            ],
          ),
        );
      },
    ),
  );
}

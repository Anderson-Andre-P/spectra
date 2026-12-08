import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../home_strings.dart';

/// Home tab: the title and a placeholder until the app's content lands.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.x2l,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Text(
                HomeStrings.title,
                style: AppTypography.display.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            const Expanded(
              child: AppEmptyView(
                icon: Icons.hourglass_empty,
                title: HomeStrings.emptyTitle,
                message: HomeStrings.emptyMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

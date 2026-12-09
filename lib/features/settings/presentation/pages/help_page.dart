import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/help_bloc.dart';
import '../help_strings.dart';
import '../widgets/contact_card.dart';
import '../widgets/faq_card.dart';

/// The help center: search, the questions and the contact card. Reads
/// [HelpBloc] from the context. [onEmail] and [onOpenSite] report whether
/// anything could open the link; when not, a message says so.
class HelpPage extends StatelessWidget {
  const HelpPage({
    super.key,
    required this.onBack,
    required this.onEmail,
    required this.onOpenSite,
  });

  final VoidCallback onBack;
  final Future<bool> Function() onEmail;
  final Future<bool> Function() onOpenSite;

  Future<void> _open(
    BuildContext context,
    Future<bool> Function() launch,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = HelpStrings.of(context).cannotOpen;
    if (!await launch()) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = HelpStrings.of(context);
    final c = context.colors;
    final bloc = context.read<HelpBloc>();
    final state = context.watch<HelpBloc>().state;
    return Scaffold(
      appBar: AppTopBar(title: s.title, showBack: true, onBack: onBack),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.x2l,
        ),
        children: [
          Text(
            s.heading,
            style: AppTypography.display.copyWith(color: c.textPrimary),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            s.subtitle,
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: AppSpacing.lg),
          TextField(
            key: const ValueKey('help-search'),
            onChanged: (q) => bloc.add(HelpQueryChanged(q)),
            textInputAction: TextInputAction.search,
            style: AppTypography.body.copyWith(color: c.textPrimary),
            decoration: InputDecoration(
              hintText: s.searchHint,
              prefixIcon: Icon(
                Icons.search,
                size: AppSizes.iconField,
                color: c.textMuted,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SectionOverline(s.sectionTitle),
              if (state.visible.isNotEmpty)
                AppButton(
                  label: state.allExpanded ? s.collapseAll : s.expandAll,
                  onPressed: () => bloc.add(const HelpExpandAllToggled()),
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.xs,
                  expanded: false,
                ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          if (state.visible.isEmpty)
            AppEmptyView(
              icon: Icons.search_off,
              title: s.emptyTitle,
              message: s.emptyMessage,
            )
          else
            for (final item in state.visible) ...[
              FaqCard(
                key: ValueKey('faq-${item.id}'),
                item: item,
                expanded: state.expanded.contains(item.id),
                onTap: () => bloc.add(HelpItemToggled(item.id)),
              ),
              SizedBox(height: AppSpacing.md),
            ],
          ContactCard(
            strings: s,
            onEmail: () => _open(context, onEmail),
            onOpenSite: () => _open(context, onOpenSite),
          ),
        ],
      ),
    );
  }
}

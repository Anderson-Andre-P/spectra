import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_section_tabs.dart';
import '../../application/tab_bloc.dart';
import '../device_strings.dart';
import 'apps_tab.dart';
import 'device_tab.dart';
import 'network_tab.dart';
import 'system_info_tab.dart';
import 'wireless_tab.dart';

/// The tabs of the system screen, in order.
enum SystemTab {
  system(),
  device(),
  network(),
  wireless(),
  apps(),
  tests();

  const SystemTab();

  String label(DeviceStrings s) => switch (this) {
    system => s.tabSystemInfo,
    device => s.tabDevice,
    network => s.tabNetwork,
    wireless => s.tabWireless,
    apps => s.tabApps,
    tests => s.tabTests,
  };

  /// The page heading: the tab's name, except [tests], which keeps "System"
  /// (the design shows the Tests pill under the System heading).
  String title(DeviceStrings s) =>
      this == tests ? s.tabSystemInfo : label(s);

  /// What the tab shows; null for [tests], whose content the caller gives
  /// ([SystemPage.testsTab]).
  Widget? get content => switch (this) {
    system => const SystemInfoTab(),
    device => const DeviceTab(),
    network => const NetworkTab(),
    wireless => const WirelessTab(),
    apps => const AppsTab(),
    tests => null,
  };
}

/// System tab: the phone's software, identity, connectivity, apps and
/// capability checks, one pill tab each. Needs a [TabBloc]; the
/// reading of each tab comes from the bloc [provide] puts around it, so only
/// the tab on screen reads (and polls). The tests tab shows [testsTab].
class SystemPage extends StatelessWidget {
  const SystemPage({super.key, required this.provide, required this.testsTab});

  /// Wraps the [child] of [tab] with the bloc it reads.
  final Widget Function(SystemTab tab, Widget child) provide;

  /// The content of [SystemTab.tests].
  final WidgetBuilder testsTab;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocBuilder<TabBloc, int>(
              builder: (context, selected) => Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.md,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          SystemTab.values[selected].title(s),
                          style: AppTypography.heading.copyWith(
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: AppSpacing.screen,
                      child: AppSectionTabs(
                        tabs: [
                          for (final t in SystemTab.values)
                            AppTab(label: t.label(s)),
                        ],
                        selected: selected,
                        onChanged: (i) =>
                            context.read<TabBloc>().add(TabSelected(i)),
                      ),
                    ),
                    Expanded(
                      child: KeyedSubtree(
                        key: ValueKey(SystemTab.values[selected]),
                        child: provide(
                          SystemTab.values[selected],
                          SystemTab.values[selected].content ??
                              testsTab(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_nav.dart';
import '../home_strings.dart';

/// The tabbed area: the current tab plus the bottom navigation.
class HomeShell extends StatelessWidget {
  const HomeShell({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final strings = HomeStrings.of(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        onTap: onTabSelected,
        items: [
          AppBottomNavItem(
            icon: Icons.space_dashboard,
            label: strings.tabDashboard,
          ),
          AppBottomNavItem(icon: Icons.tune, label: strings.tabHardware),
          AppBottomNavItem(icon: Icons.insights, label: strings.tabSensors),
          AppBottomNavItem(icon: Icons.info, label: strings.tabSystem),
        ],
      ),
    );
  }
}

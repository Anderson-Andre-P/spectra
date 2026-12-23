import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_section_tabs.dart';

import '../../helpers/pump_app.dart';

void main() {
  const tabs = [
    AppTab(label: 'System'),
    AppTab(label: 'Device'),
    AppTab(label: 'Apps', count: 3),
  ];

  testBothThemes('the active pill is filled with primary', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      AppSectionTabs(tabs: tabs, selected: 1, onChanged: (_) {}),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final active = tester.widget<DecoratedBox>(
      find.byKey(AppSectionTabs.activeKey),
    );
    expect((active.decoration as BoxDecoration).color, colors.primary);
    expect(find.byKey(AppSectionTabs.activeKey), findsOneWidget);
    expect(find.text('Apps 3'), findsOneWidget);
  });

  testWidgets('tapping a pill reports its index', (tester) async {
    int? tapped;
    await pumpApp(
      tester,
      AppSectionTabs(tabs: tabs, selected: 0, onChanged: (i) => tapped = i),
    );
    await tester.tap(find.text('Device'));
    expect(tapped, 1);
  });

  testWidgets('pills are at least 44 tall and expose selected state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      AppSectionTabs(tabs: tabs, selected: 0, onChanged: (_) {}),
    );
    expect(
      tester.getSize(find.byType(InkWell).first).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSemantics(find.text('System')),
      matchesSemantics(
        label: 'System',
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        isEnabled: true,
        hasEnabledState: true,
        hasSelectedState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/theme/app_typography.dart';
import 'package:spectra/core/widgets/app_bottom_nav.dart';

import '../../helpers/pump_app.dart';

const _items = [
  AppBottomNavItem(icon: Icons.space_dashboard, label: 'Dashboard'),
  AppBottomNavItem(icon: Icons.tune, label: 'Hardware'),
  AppBottomNavItem(icon: Icons.insights, label: 'Sensores'),
  AppBottomNavItem(icon: Icons.info, label: 'Sistema'),
];

Widget _nav({int index = 0, ValueChanged<int>? onTap}) =>
    AppBottomNav(items: _items, currentIndex: index, onTap: onTap ?? (_) {});

Finder get _pill => find.byKey(const ValueKey('bottom-nav-pill'));

void main() {
  testBothThemes('shows the label only on the selected tab', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _nav(index: 1), dark: dark);
    expect(find.text('Hardware'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Sensores'), findsNothing);
    expect(find.text('Sistema'), findsNothing);
  });

  testBothThemes('selected pill is 44 high, radius 22, tinted, 13 bold', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _nav(), dark: dark);
    expect(tester.getSize(_pill).height, AppSizes.navPill);
    final box = tester.widget<DecoratedBox>(_pill);
    final deco = box.decoration as BoxDecoration;
    expect(deco.color, c.primarySubtle);
    expect(deco.borderRadius, AppRadius.brXl);
    final label = tester.widget<Text>(find.text('Dashboard'));
    expect(label.style!.fontSize, AppTypography.navLabel.fontSize);
    expect(label.style!.fontWeight, FontWeight.w700);
    expect(label.style!.color, c.primaryForeground);
    final icon = tester.widget<Icon>(find.byIcon(Icons.space_dashboard));
    expect(icon.color, c.primaryForeground);
    expect(icon.size, AppSizes.icon);
    // icon and label side by side, 8 apart
    expect(
      tester.getTopLeft(find.text('Dashboard')).dx -
          tester.getTopRight(find.byIcon(Icons.space_dashboard)).dx,
      AppSpacing.sm,
    );
  });

  testBothThemes('unselected tabs are muted icons in a 56 wide slot', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _nav(), dark: dark);
    expect(tester.widget<Icon>(find.byIcon(Icons.tune)).color, c.textMuted);
    expect(tester.widget<Icon>(find.byIcon(Icons.tune)).size, AppSizes.icon);
    final slot = find.ancestor(
      of: find.byIcon(Icons.tune),
      matching: find.byKey(const ValueKey('bottom-nav-tab-1')),
    );
    expect(tester.getSize(slot).width, AppSizes.navTab);
    expect(tester.getSize(slot).height, AppSizes.navPill);
  });

  testBothThemes('tabs row is 60 high under a 1px top border, square', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _nav(), dark: dark);
    expect(
      tester.getSize(find.byType(AppBottomNav)).height,
      1 + AppSizes.navTabs,
    );
    final border = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('bottom-nav-border')),
    );
    final deco = border.decoration as BoxDecoration;
    expect(deco.color, c.border);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(AppBottomNav),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, c.card);
    expect(material.shape, isNull);
  });

  testWidgets('the system inset adds to the bar below the tabs', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 102);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(bottomNavigationBar: _nav()),
      ),
    );
    expect(
      tester.getSize(find.byType(AppBottomNav)).height,
      1 + AppSizes.navTabs + 34,
    );
  });

  testBothThemes('tabs are spread with a 20 margin and report taps', (
    tester,
    dark,
  ) async {
    int? tapped;
    await pumpApp(tester, _nav(onTap: (i) => tapped = i), dark: dark);
    expect(tester.getTopLeft(_pill).dx, AppSpacing.xl);
    await tester.tap(find.byIcon(Icons.insights));
    expect(tapped, 2);
    await tester.tap(find.byIcon(Icons.info));
    expect(tapped, 3);
  });

  testBothThemes('every tab has a screen reader label; selected is marked', (
    tester,
    dark,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _nav(index: 0), dark: dark);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('bottom-nav-tab-0'))),
      matchesSemantics(
        label: 'Dashboard',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    for (final label in ['Hardware', 'Sensores', 'Sistema']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    handle.dispose();
  });

  testBothThemes('text scale 2.0 on a 360 wide phone does not overflow', (
    tester,
    dark,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final index in [0, 1, 2, 3]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(bottomNavigationBar: _nav(index: index)),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}

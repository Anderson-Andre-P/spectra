import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_bottom_nav.dart';
import 'package:spectra/core/widgets/app_card.dart';
import 'package:spectra/core/widgets/app_list_tile.dart';
import 'package:spectra/core/widgets/app_state_views.dart';
import 'package:spectra/core/widgets/app_top_bar.dart';
import 'package:spectra/core/widgets/section_overline.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('card is tappable when onTap is set', (tester, dark) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppCard(onTap: () => taps++, child: const Text('c')),
      dark: dark,
    );
    await tester.tap(find.text('c'));
    expect(taps, 1);
  });

  testWidgets('list tile shows title, subtitle and handles taps', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppListTile(title: 'T', subtitle: 'S', onTap: () => taps++),
    );
    await tester.tap(find.text('T'));
    expect(find.text('S'), findsOneWidget);
    expect(taps, 1);
  });

  testBothThemes('bottom nav reports the tapped index', (tester, dark) async {
    int? tapped;
    await pumpApp(
      tester,
      AppBottomNav(
        items: const [
          AppBottomNavItem(icon: Icons.home_outlined, label: 'Início'),
          AppBottomNavItem(icon: Icons.person_outline, label: 'Perfil'),
        ],
        currentIndex: 0,
        onTap: (i) => tapped = i,
      ),
      dark: dark,
    );
    await tester.tap(find.text('Perfil'));
    expect(tapped, 1);
  });

  testBothThemes('bottom nav draws the current tab in the blue foreground', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(
      tester,
      AppBottomNav(
        items: const [
          AppBottomNavItem(icon: Icons.home_outlined, label: 'Início'),
          AppBottomNavItem(icon: Icons.person_outline, label: 'Perfil'),
        ],
        currentIndex: 0,
        onTap: (_) {},
      ),
      dark: dark,
    );
    expect(
      tester.widget<Text>(find.text('Início')).style!.color,
      c.primaryForeground,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
      c.primaryForeground,
    );
    expect(tester.widget<Text>(find.text('Perfil')).style!.color, c.textMuted);
  });

  testBothThemes('bottom nav has rounded top corners and square bottom', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      AppBottomNav(
        items: const [
          AppBottomNavItem(icon: Icons.home_outlined, label: 'Início'),
          AppBottomNavItem(icon: Icons.settings_outlined, label: 'Ajustes'),
        ],
        currentIndex: 0,
        onTap: (_) {},
      ),
      dark: dark,
    );
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(AppBottomNav),
            matching: find.byType(Material),
          )
          .first,
    );
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, AppRadius.topXl);
    expect(material.clipBehavior, Clip.antiAlias);
  });

  group('bottom nav height', () {
    Future<double> heightWithInset(WidgetTester tester, double inset) async {
      tester.view.padding = FakeViewPadding(bottom: inset * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            bottomNavigationBar: AppBottomNav(
              items: const [
                AppBottomNavItem(icon: Icons.home_outlined, label: 'Início'),
                AppBottomNavItem(icon: Icons.settings_outlined, label: 'A'),
              ],
              currentIndex: 0,
              onTap: (_) {},
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(AppBottomNav)).height;
    }

    testWidgets('is the design-system 64 with no system inset', (tester) async {
      expect(await heightWithInset(tester, 0), 64);
    });

    testWidgets('a small inset fits inside the 64', (tester) async {
      expect(await heightWithInset(tester, 12), 64);
    });

    testWidgets('a home indicator shrinks the content to 48 instead of '
        'stacking on top of 64', (tester) async {
      expect(await heightWithInset(tester, 34), 48 + 34);
    });

    testWidgets('a tall Android nav inset still keeps the content at 48', (
      tester,
    ) async {
      expect(await heightWithInset(tester, 48), 48 + 48);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('top bar shows its title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(appBar: AppTopBar(title: 'Início')),
      ),
    );
    expect(find.text('Início'), findsOneWidget);
  });

  testWidgets('section overline is upper-cased', (tester) async {
    await pumpApp(tester, const SectionOverline('Resumo'));
    expect(find.text('RESUMO'), findsOneWidget);
  });

  testBothThemes('empty view without action renders no button', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppEmptyView(
        icon: Icons.inbox_outlined,
        title: 'Vazio',
        message: 'Nada',
      ),
      dark: dark,
    );
    expect(find.text('Vazio'), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.inbox_outlined)).color,
      (dark ? AppColors.dark : AppColors.light).primaryForeground,
    );
    expect(find.byType(ButtonStyleButton), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('empty view action is tappable', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppEmptyView(
        icon: Icons.inbox_outlined,
        title: 'Vazio',
        message: 'Nada',
        actionLabel: 'Criar',
        onAction: () => taps++,
      ),
    );
    await tester.tap(find.text('Criar'));
    expect(taps, 1);
  });

  testWidgets('error view retries', (tester) async {
    var retries = 0;
    await pumpApp(
      tester,
      AppErrorView(
        title: 'Erro',
        message: 'm',
        retryLabel: 'Tentar novamente',
        onRetry: () => retries++,
      ),
    );
    await tester.tap(find.text('Tentar novamente'));
    expect(retries, 1);
  });

  testWidgets('loading view shows a progress indicator', (tester) async {
    await pumpApp(tester, const AppLoadingView());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testBothThemes('the error view adds the code and a secondary link', (
    tester,
    dark,
  ) async {
    var reported = 0;
    await pumpApp(
      tester,
      AppErrorView(
        title: 'Não foi possível carregar',
        message: 'Verifique a conexão e tente novamente.',
        code: 'ERR-503',
        retryLabel: 'Tentar novamente',
        onRetry: () {},
        secondaryLabel: 'Reportar problema',
        onSecondary: () => reported++,
      ),
      dark: dark,
    );
    expect(find.textContaining('ERR-503'), findsOneWidget);
    await tester.tap(find.text('Reportar problema'));
    expect(reported, 1);
  });
}

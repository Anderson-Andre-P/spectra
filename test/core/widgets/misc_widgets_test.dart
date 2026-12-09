import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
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

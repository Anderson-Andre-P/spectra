import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/theme/app_typography.dart';
import 'package:spectra/core/theme/theme_context.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('palettes', () {
    test('the surfaces and text follow the design values', () {
      const l = AppColors.light;
      const d = AppColors.dark;
      expect(l.border, const Color(0xFFE9EDF3));
      expect(l.sunken, const Color(0xFFF1F5F9));
      expect(l.textSecondary, const Color(0xFF5B6679));
      expect(d.border, const Color(0xFF222C3A));
      expect(d.track, const Color(0xFF222C3A));
      expect(d.primarySubtle, const Color(0xFF1B2F52));
      expect(d.textPrimary, const Color(0xFFD8DEE8));
      expect(d.textSecondary, const Color(0xFFA9B3C4));
      expect(d.textMuted, const Color(0xFF9099A8));
      expect(d.dangerSubtle, const Color(0xFF581D1D));
      expect(d.danger, const Color(0xFFF28B8B));
    });

    test('light uses the light design-system values', () {
      final c = AppTheme.light().extension<AppColors>()!;
      expect(c.primary, const Color(0xFF004AC6));
      expect(c.screen, const Color(0xFFF7F9FB));
      expect(c.textPrimary, const Color(0xFF111C2E));
      expect(c.danger, const Color(0xFFC81E1E));
    });

    test(
      'blue foreground: the primary blue on light, a light blue on dark',
      () {
        expect(AppColors.light.primaryForeground, const Color(0xFF004AC6));
        expect(AppColors.dark.primaryForeground, const Color(0xFF8DB4F8));
      },
    );

    test('strong tones are the same solid colours in both themes', () {
      for (final c in [AppColors.light, AppColors.dark]) {
        expect(c.successStrong, const Color(0xFF12855B));
        expect(c.alertStrong, const Color(0xFFB24A08));
        expect(c.dangerStrong, const Color(0xFFC81E1E));
        expect(c.infoStrong, const Color(0xFF0E7490));
      }
    });

    test('dark uses the dark design-system values', () {
      final c = AppTheme.dark().extension<AppColors>()!;
      expect(c.primary, const Color(0xFF2B6BE2));
      expect(c.primaryHover, const Color(0xFF2259C2));
      expect(c.screen, const Color(0xFF0D1218));
      expect(c.card, const Color(0xFF151B25));
      expect(c.onPrimary, const Color(0xFFFFFFFF));
    });

    test('lerp at 1 reaches the target palette', () {
      expect(
        AppColors.light.lerp(AppColors.dark, 1).screen,
        AppColors.dark.screen,
      );
    });
  });

  group('ThemeData', () {
    test('brightness and scaffold follow the palette', () {
      expect(AppTheme.light().brightness, Brightness.light);
      expect(AppTheme.dark().brightness, Brightness.dark);
      expect(AppTheme.light().scaffoldBackgroundColor, const Color(0xFFF7F9FB));
      expect(AppTheme.dark().colorScheme.primary, const Color(0xFF2B6BE2));
    });

    test('white goes on the solid blue in both themes', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
      }
    });

    test('content on the tint and on error follows the palette', () {
      for (final (theme, c) in [
        (AppTheme.light(), AppColors.light),
        (AppTheme.dark(), AppColors.dark),
      ]) {
        expect(theme.colorScheme.onPrimaryContainer, c.primaryForeground);
        expect(theme.colorScheme.onError, c.card);
      }
    });

    test('dark mode has no shadows', () {
      expect(AppTheme.dark().extension<AppShadows>()!.elev1, isEmpty);
      expect(AppTheme.light().extension<AppShadows>()!.elev1, isNotEmpty);
    });
  });

  test('typography matches the design-system scale', () {
    expect(AppTypography.display.fontSize, 26);
    expect(AppTypography.display.letterSpacing, -0.7);
    expect(AppTypography.display.fontWeight, FontWeight.w700);
    expect(AppTypography.body.fontSize, 13.5);
    expect(AppTypography.overline.letterSpacing, 0.9);
  });

  test('spacing and radius scales', () {
    expect(AppSpacing.xl, 20);
    expect(AppSpacing.x4l, 40);
    expect(AppRadius.md, 12);
    expect(AppRadius.xl, 22);
    expect(AppSizes.buttonLg, 52);
    expect(AppSizes.bottomNav, 64);
    expect(AppSizes.bottomNavContent, 48);
    expect(AppSizes.navTabs, 60);
    expect(AppSizes.navPill, 44);
    expect(AppSizes.navTab, 56);
    expect(AppTypography.navLabel.fontSize, 13);
    expect(AppTypography.navLabel.fontWeight, FontWeight.w700);
    expect(AppSizes.chip, 32);
    expect(AppSizes.segment, 36);
    expect(AppSizes.segmentTrack, 46);
    expect(AppSizes.statBadge, 28);
  });

  test('chart card tokens match the "Cartão de gráfico" frame', () {
    expect(AppSpacing.xsPlus, 6);
    expect(AppSpacing.smPlus, 10);
    expect(AppRadius.badge, 8);
    expect(AppSizes.statBadgeIcon, 16);
    expect(AppSizes.chartPlot, 56);
    expect(AppSizes.chartLine, 2);
    expect(AppSizes.legendDot, 6);
    final lines = {
      AppTypography.chartTitle: 13,
      AppTypography.chartValue: 36,
      AppTypography.chartUnit: 15,
      AppTypography.chartCaption: 14,
      AppTypography.chartMicro: 12,
    };
    for (final MapEntry(key: style, value: line) in lines.entries) {
      expect(style.fontSize! * style.height!, closeTo(line, 1e-9));
    }
    expect(AppTypography.chartTitle.fontWeight, FontWeight.w600);
    expect(AppTypography.chartTitle.letterSpacing, 0.8);
  });

  testWidgets('context.colors reads the active palette', (tester) async {
    late Color card;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(
          builder: (context) {
            card = context.colors.card;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(card, const Color(0xFF151B25));
  });
}

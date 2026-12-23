import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';

void main() {
  test('every accent has a solid and a tint in both themes', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      for (final accent in AppAccent.values) {
        expect(colors.accent(accent).a, 1);
        expect(colors.accentTint(accent).a, 1);
      }
    }
  });

  test('the design pairs: violet and red', () {
    expect(AppColors.light.accent(AppAccent.violet), const Color(0xFF7C3AED));
    expect(AppColors.dark.accent(AppAccent.violet), const Color(0xFFA78BFA));
    expect(AppColors.light.accentTint(AppAccent.red), const Color(0xFFFEE2E2));
    expect(AppColors.dark.accentTint(AppAccent.red), const Color(0xFF3F1D1D));
  });

  test('track, grid and divider differ between themes', () {
    expect(AppColors.light.track, isNot(AppColors.dark.track));
    expect(AppColors.light.grid, const Color(0xFFE9EDF3));
    expect(AppColors.dark.divider, const Color(0xFF222C3A));
  });

  test('lerp and copyWith keep the accents', () {
    final mid = AppColors.light.lerp(AppColors.dark, 1);
    expect(mid.accent(AppAccent.sky), AppColors.dark.accent(AppAccent.sky));
    expect(AppColors.light.copyWith().accents, AppColors.light.accents);
  });

  test('a hero tone is a two-colour gradient', () {
    for (final tone in AppHeroTone.values) {
      expect(tone.gradient.colors, [tone.start, tone.end]);
    }
  });
}

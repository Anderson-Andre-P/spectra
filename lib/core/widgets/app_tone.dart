import 'package:flutter/painting.dart';

import '../theme/app_colors.dart';

/// Semantic tone of a badge, banner or toast.
enum AppTone { neutral, primary, success, alert, danger, info }

/// Foreground (text and icons on a surface or on the tint) and background
/// (subtle tint) colours of each [AppTone].
extension AppToneColors on AppColors {
  Color toneForeground(AppTone tone) => switch (tone) {
    AppTone.neutral => textSecondary,
    AppTone.primary => primaryForeground,
    AppTone.success => success,
    AppTone.alert => alert,
    AppTone.danger => danger,
    AppTone.info => info,
  };

  /// Solid fill of a badge that carries a white [onPrimary] icon: every
  /// tone reaches 3:1 under white in both themes.
  Color toneSolid(AppTone tone) => switch (tone) {
    AppTone.neutral => textMuted,
    AppTone.primary => primary,
    AppTone.success => successStrong,
    AppTone.alert => alertStrong,
    AppTone.danger => dangerStrong,
    AppTone.info => infoStrong,
  };

  Color toneBackground(AppTone tone) => switch (tone) {
    AppTone.neutral => sunken,
    AppTone.primary => primarySubtle,
    AppTone.success => successSubtle,
    AppTone.alert => alertSubtle,
    AppTone.danger => dangerSubtle,
    AppTone.info => infoSubtle,
  };
}

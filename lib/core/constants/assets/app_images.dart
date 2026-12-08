/// Raster images (png, jpg, webp) under `assets/images/`.
///
/// One constant per file; the file name is the snake_case form of the
/// constant. Example: `static const appLogo = '$_base/app_logo.png';` for
/// `assets/images/app_logo.png`. Never write an asset path inside a widget.
abstract final class AppImages {
  static const _base = 'assets/images';

  /// Launcher icon source (full bleed, mark on the primary colour).
  static const appIcon = '$_base/app_icon.png';

  /// Adaptive-icon foreground (transparent, mark inside the safe zone).
  static const appIconForeground = '$_base/app_icon_foreground.png';

  /// White mark on transparent, centred on the native splash.
  static const splashLogo = '$_base/splash_logo.png';
}

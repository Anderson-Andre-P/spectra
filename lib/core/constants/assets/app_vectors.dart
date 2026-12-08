/// SVG files, rendered with `SvgPicture.asset` under `assets/vectors/`.
///
/// One constant per file; the file name is the snake_case form of the
/// constant. Example: `static const emptyState = '$_base/empty_state.svg';` for
/// `assets/vectors/empty_state.svg`. Never write an asset path inside a widget.
abstract final class AppVectors {
  static const _base = 'assets/vectors';

  /// White spectrum mark, drawn to sit on the primary colour.
  static const spectraMark = '$_base/spectra_mark.svg';
}

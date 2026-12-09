---
paths: ["assets/**"]
---

# Assets

`assets/` is organised by **type**: `vectors/` (svg, rendered with
`flutter_svg`), `fonts/`, and `images/` — the launcher icon and native splash
sources only, read by `flutter_launcher_icons` / `flutter_native_splash`, not
bundled in the app.

- **Naming rule:** a file's name is the `snake_case` form of the Dart constant
  that names it in `AppVectors` (`lib/core/constants/assets/`) — e.g.
  `AppVectors.spectraMark` → `assets/vectors/spectra_mark.svg`. Derive the name from the constant; don't
  invent one ad hoc.
- Every asset path referenced from Dart goes through `core/constants/assets/`
  — never a literal path in a widget (see the `flutter-ui-constants` skill).
- Flutter's asset directory declarations are **not** recursive: a new
  subfolder needs its own line under `flutter: assets:` in `pubspec.yaml`.
- Fonts (Inter 400/500/700, OFL) are declared under `flutter: fonts:` and read
  through the theme (`AppTypography`), never per widget.
- Folder and file names are English.

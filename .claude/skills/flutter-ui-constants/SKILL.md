---
name: flutter-ui-constants
description: Keeping literals out of Flutter widgets — user-facing strings in per-feature string-constant classes, asset paths in asset-constant classes, colours from the theme, spacing, radii, sizes, durations and text styles from design tokens that scale with the screen. Use when writing or editing a screen or widget, adding a label, message, dialog text, image or sound path, colour, padding, SizedBox gap, border radius or font size, reviewing a diff for hard-coded UI values, or preparing text for translation or flavor/theme changes.
metadata:
  version: "1.1"
  scope: portable
---

# flutter-ui-constants

A widget describes *structure*. Every value that could change with wording, brand, theme or screen size comes from a named constant.

| Value | Not in a widget as… | Lives in | Read as |
|---|---|---|---|
| Feature text | `Text('Salvar')`, `title: 'Erro'`, `hintText: '…'` | `features/<f>/presentation/<f>_strings.dart` | `SettingsStrings.title` |
| Text shared by `core/widgets` and several features | — | `core/constants/strings/common_strings.dart` | `CommonStrings.cancel` |
| Asset path | `'assets/images/logo.png'` | `core/constants/assets/` (`AppImages`, `AppVectors`, `AppAudios`) | `AppImages.<file>` |
| Colour | `Colors.red`, `Color(0xFF…)` | `AppColors.light` / `AppColors.dark` (a `ThemeExtension`) | `context.colors.textPrimary` |
| Spacing / radius / size | `EdgeInsets.all(16)`, `SizedBox(height: 8)`, `BorderRadius.circular(12)`, `16.w` | `core/theme/app_tokens.dart` (`AppSpacing`, `AppRadius`, `AppSizes`) | `AppSpacing.lg`, `AppRadius.brMd`, `AppSizes.iconBox` |
| Duration / curve | `Duration(milliseconds: 200)` | `AppDurations` (same file) | `AppDurations.dialog` |
| Text style | `TextStyle(fontSize: 14)` | `core/theme/app_typography.dart` | `AppTypography.label.copyWith(color: context.colors.textPrimary)` |
| Shadow | `BoxShadow(…)` | `AppShadows` (a `ThemeExtension`; empty in dark) | `context.shadows` |

`audit-golden-rules` finds strings, colours, spacing and radii mechanically (`no-literal-user-strings`, `no-colour-literals`, `no-spacing-literals`, `no-radius-literals`).

## Strings

- One `abstract final class <Feature>Strings` per feature, next to its pages in `presentation/`, with `static const` fields and a header comment naming the language (pt-BR). Text used by `core/widgets` or by more than one feature goes to `CommonStrings`; a feature never imports another feature's strings.
- Group related fields under a comment; name by role, not by wording (`taskDone`, not `realizado`).
- Parameterised text is a small static function in the same class (`static String greeting(String name) => 'Olá, $name';`), never an interpolated literal in the widget.
- Accessibility labels, tooltips, hints, dialog titles, button labels and snackbar messages all count as user-facing.
- Not user-facing, so fine in code: log messages, map keys, route paths, test keys (use key constants).

## Assets

Every path goes through the asset-constant classes; they are the only place that knows the folder layout. One constant per file, named after the file (`appLogo` → `app_logo.png`). Declare each asset subfolder in `pubspec.yaml` (declarations are not recursive).

## Tokens and screen scaling

- Sizes follow the screen through `flutter_screenutil_plus`, on the `AppScreen.designSize` frame (390 × 844, the FigCraft frame size), **but only inside the tokens**: `.w` widths; `.r` heights, radii, spacing and square shapes; `.sp` fonts. Never `.h`: a taller screen shows more content, it does not stretch a box. A widget writes `AppSpacing.lg`, never `16.w` or `16.r`.
- Tokens are **getters**, so they are not `const`: `EdgeInsets.all(AppSpacing.lg)` cannot be `const`, and that is expected.
- A new size the design needs goes into the right token class with a doc comment saying where it is used, not inline.
- Colours: widgets read semantic roles from `context.colors` (`textSecondary`, `primarySubtle`, `danger`, …), so light and dark both work. A new role is added to **both** `AppColors.light` and `AppColors.dark`, and a new text/background pair to `test/core/theme/contrast_test.dart`.
- Not scaled on purpose: the 44px minimum touch target, the focus ring, hairlines, durations and shadows.
- Zero is not a spacing literal (`EdgeInsets.zero`, `SizedBox.shrink()`); `Colors.transparent` is allowed.
- A value used once and truly local to a painter or animation can stay in the widget file as a private named constant — never as an inline number.

## When you meet a literal that was copied from a reference

Copying a reference widget faithfully does not excuse the literal: move it to the constant with its **current value** so the screen looks the same, then reference the constant. If a file is too large to convert now, baseline it in the audit config with a reason instead of adding more.

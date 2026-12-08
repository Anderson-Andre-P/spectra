---
name: flutter-accessibility
description: Use when writing or reviewing a Flutter screen or widget that a screen reader (TalkBack, VoiceOver), a large system font or a low-vision user will meet — an icon-only button, a tappable row or card, a toggle or selectable item, an image, a chart, a counter or status that changes, a new colour pair — or when asked for an accessibility (a11y) review or audit, or a semantics, tap-target, contrast or text-scale test fails.
metadata:
  version: "1.0"
  scope: project
---

# flutter-accessibility

Mobile only (TalkBack and VoiceOver). The template already does most of the
work inside `core/widgets`; a new screen stays accessible by **using those
widgets, describing state rather than re-labelling, and proving it with the
semantics tests below**. Code that looks right but ships without those tests
has not been checked — the widget code is the easy half.

## What every widget must carry

| Element | Do | Not |
|---|---|---|
| Icon-only action | `AppIconButton(label: …)` — it gives the 44px target, the screen-reader label and the long-press tooltip | a bare `Icon` in a `GestureDetector`/`InkWell` |
| Any custom tappable | `AppInteractive` (focus ring, pressed state) inside `MergeSemantics` + `Semantics(button: true, enabled: …, label: …)`, at least `AppSizes.minTouchTarget` on each side | a hit area the size of the glyph |
| On/off or selected item (favourite, filter, tab) | **one fixed label + a state flag** (`toggled:`, `checked:`, `selected:` with `inMutuallyExclusiveGroup:` for one-of-many); if the core widget lacks the flag, add a parameter to it | swapping the label (`Favoritar` / `Remover dos favoritos`): the reader then never says "selected" or "on" |
| Tappable row / card | the row's texts merge into the tap node and read as one sentence ("Café especial, R$ 29,90"); inner buttons stay separate nodes | an extra `Semantics(label:)` that repeats the visible text |
| Image next to text that names it | `ExcludeSemantics` (the text already says it) | a label that duplicates the name |
| Image that carries meaning alone | `semanticLabel:` from `*_strings.dart` | no label, or the file name |
| Decorative icon, divider, background | nothing — an `Icon` without `semanticLabel` is already silent; wrap custom paint in `ExcludeSemantics` | a label on decoration |
| Chart, ring, progress | `Semantics(label: what, value: reading)` over `ExcludeSemantics(child: paint)` — see `AppProgressRing` | leaving a `CustomPaint` mute |
| Value that changes without a tap (counter, inline error, toast) | `Semantics(liveRegion: true)` — see `AppInlineAlert`, `AppNumberStepper` | relying on the user to swipe back to it |
| Form field | `AppTextField` with a visible label; the error text says what to fix | hint text as the only label |

Every label, hint, value and tooltip is user-facing pt-BR copy: it goes in
`*_strings.dart` like any other text (`flutter-ui-constants`).

## Text scale and contrast

- **Text grows up to 200%.** No fixed `height` around text — use `minHeight`,
  let rows wrap, give long names `maxLines` + `TextOverflow.ellipsis`. Clamp
  scaling only inside a fixed-height bar, with
  `MediaQuery.withClampedTextScaling(maxScaleFactor: AppSizes.barTextScaleMax)`.
- **Colours come in tested pairs.** 4.5:1 for text, 3:1 for icons and control
  borders, in both themes. Use the roles that already pass
  (`textPrimary`/`textSecondary`/`textMuted` on `screen`/`card`, `alertText`
  for alert-coloured text, …). A **new foreground/background pair** gets a
  line in `test/core/theme/contrast_test.dart` (`text` or the 3:1 list) in the
  same change — that test is what makes "it passes AA" true.

## The tests that prove it

A new widget's test file gets a semantics test; a new screen joins the
screen-wide checks. Copy these shapes:

```dart
testWidgets('favourite is a toggled button with a fixed label', (tester) async {
  final handle = tester.ensureSemantics();
  await pumpApp(tester, ProductTile(/* … */ isFavourite: true));
  expect(
    tester.getSemantics(find.byIcon(Icons.favorite)),
    isSemantics(
      label: CommonStrings.favorite,
      isButton: true,
      hasToggledState: true,
      isToggled: true,
      hasTapAction: true,
      hasEnabledState: true,
      isEnabled: true,
      isFocusable: true,
    ),
  );
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));    // 44 × 44
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline)); // no mute buttons
  handle.dispose();
});
```

- **New page** → add it to the map in
  `test/features/examples/presentation/tap_targets_test.dart` (or the same
  test in its own feature), and make sure the 200% text test in
  `test/features/examples/examples_flow_test.dart`
  (`textScaleFactorTestValue = 2` + `tester.takeException()` is `null`) opens it.
- Use `iOSTapTargetGuideline` (44, `AppSizes.minTouchTarget`), not
  `androidTapTargetGuideline` (48): the design system's minimum is 44, so the
  Android guideline fails every core control by design.
- `textContrastGuideline` reads rendered pixels and is noisy on gradients and
  images; the token-pair test above is the source of truth for contrast.
- `isSemantics` asserts every flag you list; flags you omit are not checked.
  List the role, the state and the action — the label alone proves little.

## Audit mode

When asked to review a screen or the app, walk these and report
`path:line — problem — fix`, grouped Critical / Important / Minor:

1. `rg -n "GestureDetector|InkWell\(" lib/features` — each one without
   `Semantics`/`MergeSemantics` around it and a 44px box is Critical.
2. `rg -n "Icon\(" lib/features` next to an `onTap`/`onPressed` that is not
   `AppIconButton` — a mute or too-small button, Critical.
3. `rg -n "Image\.|CachedNetworkImage|SvgPicture" lib/features` — each needs
   `semanticLabel` or `ExcludeSemantics`, Important.
4. `rg -n "height:" lib/features` on a box that holds `Text` — clips at 200%,
   Important.
5. Labels that change with state, or `Semantics(label:)` repeating visible
   text — Important.
6. A pair of colour roles in the diff that is missing from `contrast_test.dart`
   — Important.
7. Pages missing from `tap_targets_test.dart` — Minor (until one fails).

Then run the suite (`bash scripts/test.sh`); a failing guideline test is the
finding, not a flaky test — fix the widget, never loosen the guideline.

## Manual check (human)

Automated tests cannot hear the reading order. Before release a person turns
on TalkBack (Android) and VoiceOver (iOS), swipes through each new screen and
checks that every control says what it does, in order, with its state. Ask for
it in the hand-back; never start an emulator yourself.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/widgets/app_interactive.dart';
import 'package:spectra/core/widgets/app_segmented_control.dart';

import '../../helpers/pump_app.dart';

enum _Choice { light, dark, system }

const _options = <(_Choice, String)>[
  (_Choice.light, 'Claro'),
  (_Choice.dark, 'Escuro'),
  (_Choice.system, 'Sistema'),
];

Widget _control(ValueChanged<_Choice> onChanged) => SizedBox(
  width: 320,
  child: AppSegmentedControl<_Choice>(
    options: _options,
    selected: _Choice.light,
    onChanged: onChanged,
  ),
);

void main() {
  testBothThemes('tapping an option reports its value', (tester, dark) async {
    _Choice? picked;
    await pumpApp(tester, _control((v) => picked = v), dark: dark);

    await tester.tap(find.text('Escuro'));

    expect(picked, _Choice.dark);
  });

  testBothThemes('only the selected option is flagged selected', (
    tester,
    dark,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _control((_) {}), dark: dark);

    expect(
      tester.getSemantics(find.text('Claro')),
      matchesSemantics(
        label: 'Claro',
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        isSelected: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Escuro')),
      matchesSemantics(
        label: 'Escuro',
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testBothThemes('the pill keeps the designed height inside a 44 px target', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _control((_) {}), dark: dark);

    final pill = find
        .ancestor(of: find.text('Escuro'), matching: find.byType(Material))
        .first;
    final track = find.byKey(AppSegmentedControl.trackKey);
    expect(tester.getSize(pill).height, AppSizes.segment);
    expect(tester.getSize(track).height, AppSizes.segmentTrack);
    expect(
      tester.getSize(find.byType(AppSegmentedControl<_Choice>)).height,
      AppSizes.segmentTrack,
    );
    expect(
      tester.getSemantics(find.text('Escuro')).rect.height,
      greaterThanOrEqualTo(AppSizes.minTouchTarget),
    );
  });

  testBothThemes('a tap just above the pill still picks its option', (
    tester,
    dark,
  ) async {
    _Choice? picked;
    await pumpApp(tester, _control((v) => picked = v), dark: dark);

    final pill = tester.getRect(
      find
          .ancestor(of: find.text('Escuro'), matching: find.byType(Material))
          .first,
    );
    final track = tester.getRect(find.byKey(AppSegmentedControl.trackKey));
    expect(pill.top, greaterThan(track.top));
    await tester.tapAt(Offset(pill.center.dx, (track.top + pill.top) / 2));

    expect(picked, _Choice.dark);
  });

  testBothThemes('fits at text scale 2.0', (tester, dark) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, _control((_) {}), dark: dark);

    expect(tester.takeException(), isNull);
  });

  testBothThemes('the selected segment is a solid blue pill with white text', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _control((_) {}), dark: dark);

    Material surface(String label) => tester.widget<Material>(
      find
          .descendant(
            of: find.ancestor(
              of: find.text(label),
              matching: find.byType(AppInteractive),
            ),
            matching: find.byType(Material),
          )
          .first,
    );
    TextStyle style(String label) =>
        tester.widget<Text>(find.text(label)).style!;

    expect(surface('Claro').color, c.primary);
    expect(style('Claro').color, c.onPrimary);
    expect(style('Claro').fontWeight, FontWeight.w700);
    expect(surface('Escuro').color, Colors.transparent);
    expect(style('Escuro').color, c.textMuted);
    expect(style('Escuro').fontWeight, FontWeight.w700);
  });

  testBothThemes('the focus ring on the selected pill is white', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(tester, _control((_) {}), dark: dark);

    // The selected option (Claro) is the first in focus order.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    final ring = find.descendant(
      of: find.ancestor(
        of: find.text('Claro'),
        matching: find.byType(AppInteractive),
      ),
      matching: find.byKey(AppInteractive.focusRingKey),
    );
    expect(ring, findsOneWidget);
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: ring, matching: find.byType(DecoratedBox)),
    );
    final border = (box.decoration as BoxDecoration).border! as Border;
    expect(border.top.color, c.onPrimary);
  });

  testBothThemes('framed, the track is a bordered card and the pills sit '
      'inside the border', (tester, dark) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await pumpApp(
      tester,
      SizedBox(
        width: 342,
        child: AppSegmentedControl<int>(
          options: const [
            (1, '1 min'),
            (5, '5 min'),
            (30, '30 min'),
            (60, '1 h'),
          ],
          selected: 5,
          onChanged: (_) {},
          framed: true,
        ),
      ),
      dark: dark,
    );
    final trackFinder = find.byKey(AppSegmentedControl.trackKey);
    final decoration =
        tester.widget<Container>(trackFinder).decoration! as BoxDecoration;
    expect(decoration.color, c.card);
    expect(decoration.border, Border.all(color: c.border));
    final track = tester.getRect(trackFinder);
    expect(track.height, 46);
    final pill = tester.getRect(
      find
          .descendant(
            of: find.ancestor(
              of: find.text('1 min'),
              matching: find.byType(AppInteractive),
            ),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(pill.left - track.left, 5);
    // The 36 pill is centred in its 44 target: 5 below the track's top.
    expect(pill.center.dy, track.center.dy);
    expect(pill.width, 80);
  });
}

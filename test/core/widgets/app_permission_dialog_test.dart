import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';
import 'package:spectra/core/widgets/app_permission_dialog.dart';

import '../../helpers/pump_app.dart';

const _title = 'Permitir localização';
const _body = 'Corpo do aviso.';

class _Opener extends StatelessWidget {
  const _Opener(this.onResult);

  final void Function(bool?) onResult;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async => onResult(
      await showAppPermissionDialog(
        context,
        icon: Icons.location_on,
        title: _title,
        body: _body,
        allowLabel: 'Permitir',
        notNowLabel: 'Agora não',
      ),
    ),
    child: const Text('abrir'),
  );
}

Future<void> _open(WidgetTester t, bool dark, void Function(bool?) on) async {
  await pumpApp(t, _Opener(on), dark: dark);
  await t.tap(find.text('abrir'));
  await t.pumpAndSettle();
}

void main() {
  testBothThemes('Permitir pops true', (t, dark) async {
    bool? result;
    var called = false;
    await _open(t, dark, (r) {
      result = r;
      called = true;
    });
    expect(find.text(_title), findsOneWidget);
    expect(find.text(_body), findsOneWidget);
    await t.tap(find.text('Permitir'));
    await t.pumpAndSettle();
    expect(called, isTrue);
    expect(result, isTrue);
  });

  testBothThemes('Agora não pops false', (t, dark) async {
    bool? result;
    await _open(t, dark, (r) => result = r);
    await t.tap(find.text('Agora não'));
    await t.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('dismissing by the barrier pops null', (t) async {
    var called = false;
    bool? result = true;
    await _open(t, false, (r) {
      result = r;
      called = true;
    });
    await t.tapAt(const Offset(2, 2));
    await t.pumpAndSettle();
    expect(called, isTrue);
    expect(result, isNull);
  });

  testWidgets('has a semantics label equal to the title', (t) async {
    final handle = t.ensureSemantics();
    await _open(t, false, (_) {});
    expect(find.bySemanticsLabel(_title), findsWidgets);
    handle.dispose();
  });

  testWidgets('text scale 2.0 does not overflow', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, true, (_) {});
    expect(t.takeException(), isNull);
    expect(find.text('Permitir'), findsOneWidget);
  });

  testBothThemes('the badge is a solid blue circle with a white icon', (
    t,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await _open(t, dark, (_) {});
    final badge = t.widget<AppIconBox>(find.byType(AppIconBox));
    expect(badge.solid, isTrue);
    expect(badge.circle, isTrue);
    expect(badge.tone, AppTone.primary);
    expect(t.widget<Icon>(find.byIcon(Icons.location_on)).color, c.onPrimary);
  });
}

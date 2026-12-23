import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/widgets/app_metric_tile.dart';
import 'package:spectra/core/widgets/app_sparkline.dart';
import 'package:spectra/features/device/application/section_state.dart';
import 'package:spectra/features/device/application/sensors_bloc.dart';
import 'package:spectra/features/device/domain/entities/sensors_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/widgets/hardware_sensors_tile.dart';

import '../../../helpers/pump_app.dart';

class _Mock extends MockBloc<SensorsEvent, SensorsState>
    implements SensorsBloc {}

Future<void> _pump(
  WidgetTester tester,
  SensorsState state,
  bool dark, {
  VoidCallback? onTap,
}) async {
  final bloc = _Mock();
  whenListen(bloc, const Stream<SensorsState>.empty(), initialState: state);
  await pumpApp(
    tester,
    BlocProvider<SensorsBloc>.value(
      value: bloc,
      child: SizedBox(
        width: 170,
        child: HardwareSensorsTile(onTap: onTap ?? () {}),
      ),
    ),
    dark: dark,
  );
}

void main() {
  testBothThemes('shows how many sensors there are and a line of the '
      'accelerometer', (tester, dark) async {
    var taps = 0;
    await _pump(
      tester,
      const SensorsState(
        status: SectionStatus.ready,
        info: SensorsInfo(total: 28, available: ['accelerometer']),
        history: {
          'accelerometer': [9.8, 9.9, 9.7],
        },
      ),
      dark,
      onTap: () => taps++,
    );
    final tile = tester.widget<AppMetricTile>(
      find.byKey(HardwareSensorsTile.tileKey),
    );
    expect(tile.value, '28');
    expect(tile.caption, '28 ativos');
    expect(tile.visual, isA<AppSparkline>());
    await tester.tap(find.byType(AppMetricTile));
    expect(taps, 1);
  });

  testBothThemes('before the list is read it is a dash with no line', (
    tester,
    dark,
  ) async {
    await _pump(tester, const SensorsState(), dark);
    final tile = tester.widget<AppMetricTile>(
      find.byKey(HardwareSensorsTile.tileKey),
    );
    expect(tile.value, DeviceStrings.unavailable);
    expect(tile.visual, isNull);
    expect(tile.caption, isNull);
  });
}

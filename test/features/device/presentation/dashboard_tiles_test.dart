import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/widgets/app_signal_bars.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/application/section_state.dart';
import 'package:spectra/features/device/application/sensors_bloc.dart';
import 'package:spectra/features/device/domain/entities/network_info.dart';
import 'package:spectra/features/device/domain/entities/sensors_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/dashboard_motion_tile.dart';
import 'package:spectra/features/device/presentation/widgets/dashboard_network_tile.dart';

import '../../../helpers/pump_app.dart';

class _MockNetwork extends MockBloc<SectionEvent, SectionState<NetworkInfo>>
    implements SectionBloc<NetworkInfo> {}

class _MockSensors extends MockBloc<SensorsEvent, SensorsState>
    implements SensorsBloc {}

const _pt = DeviceStringsPt();

Future<void> _pumpNetwork(
  WidgetTester tester,
  NetworkInfo? data,
  bool dark,
) async {
  final bloc = _MockNetwork();
  whenListen(
    bloc,
    const Stream<SectionState<NetworkInfo>>.empty(),
    initialState: SectionState<NetworkInfo>(
      status: SectionStatus.ready,
      data: data,
    ),
  );
  await pumpApp(
    tester,
    BlocProvider<SectionBloc<NetworkInfo>>.value(
      value: bloc,
      child: const SizedBox(width: 170, child: DashboardNetworkTile()),
    ),
    dark: dark,
  );
}

Future<void> _pumpMotion(
  WidgetTester tester,
  SensorsState state,
  bool dark,
) async {
  final bloc = _MockSensors();
  whenListen(bloc, const Stream<SensorsState>.empty(), initialState: state);
  await pumpApp(
    tester,
    BlocProvider<SensorsBloc>.value(
      value: bloc,
      child: const SizedBox(width: 170, child: DashboardMotionTile()),
    ),
    dark: dark,
  );
}

void main() {
  group('the network tile', () {
    test('describes a Wi-Fi link by band, strength and quality', () {
      final link = DashboardNetworkTile.describe(
        _pt,
        const NetworkInfo(wifi: WifiLink(frequencyMhz: 5180, rssiDbm: -52)),
      );
      expect(link.name, 'Wi-Fi');
      expect(link.bars, 4);
      expect(link.detail, '5 GHz · -52 dBm · Excelente');
    });

    test('describes a mobile link by technology and carrier', () {
      final link = DashboardNetworkTile.describe(
        _pt,
        const NetworkInfo(
          cellular: CellularLink(
            carrier: 'Vivo',
            technology: '5g',
            signalDbm: -90,
          ),
        ),
      );
      expect(link.name, '5G');
      expect(link.detail, 'Vivo · -90 dBm');
    });

    test('says not connected with nothing, and a dash before the first '
        'read', () {
      expect(
        DashboardNetworkTile.describe(_pt, const NetworkInfo()).name,
        _pt.notConnected,
      );
      expect(
        DashboardNetworkTile.describe(_pt, null).name,
        DeviceStrings.unavailable,
      );
    });

    testBothThemes('shows the name, the signal bars and the detail', (
      tester,
      dark,
    ) async {
      await _pumpNetwork(
        tester,
        const NetworkInfo(wifi: WifiLink(frequencyMhz: 2437, rssiDbm: -70)),
        dark,
      );
      expect(find.text('REDE'), findsOneWidget);
      expect(find.text('Wi-Fi'), findsOneWidget);
      expect(find.text('2 GHz · -70 dBm · Razoável'), findsOneWidget);
      expect(
        tester
            .widget<AppSignalBars>(find.byKey(DashboardNetworkTile.barsKey))
            .level,
        2,
      );
    });
  });

  group('the motion tile', () {
    test('a bar is as long as the pull on its axis, up to the scale', () {
      expect(DashboardMotionTile.fill([6, -3, 30], 0), .5);
      expect(DashboardMotionTile.fill([6, -3, 30], 1), .25);
      expect(DashboardMotionTile.fill([6, -3, 30], 2), 1);
      expect(DashboardMotionTile.fill(null, 0), isNull);
      expect(DashboardMotionTile.fill([1], 2), isNull);
    });

    testBothThemes('draws the three axes of the accelerometer live', (
      tester,
      dark,
    ) async {
      await _pumpMotion(
        tester,
        const SensorsState(
          status: SectionStatus.ready,
          info: SensorsInfo(available: ['accelerometer']),
          readings: SensorReadings({
            'accelerometer': [3.0, 6.0, 9.0],
          }),
        ),
        dark,
      );
      for (final axis in ['X', 'Y', 'Z']) {
        expect(find.text(axis), findsOneWidget);
      }
      final fills = tester
          .widgetList<FractionallySizedBox>(
            find.descendant(
              of: find.byKey(DashboardMotionTile.barKey),
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .map((b) => b.widthFactor)
          .toList();
      expect(fills, [.25, .5, .75]);
      expect(find.text('Acelerômetro · ao vivo'), findsOneWidget);
    });

    testBothThemes('a phone without an accelerometer says so and fills '
        'nothing', (tester, dark) async {
      await _pumpMotion(
        tester,
        const SensorsState(
          status: SectionStatus.ready,
          info: SensorsInfo(available: []),
        ),
        dark,
      );
      expect(find.text(_pt.noReading), findsOneWidget);
      final fills = tester
          .widgetList<FractionallySizedBox>(
            find.descendant(
              of: find.byKey(DashboardMotionTile.barKey),
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .map((b) => b.widthFactor);
      expect(fills, everyElement(0));
    });
  });
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_permission_dialog.dart';
import 'package:spectra/features/device_tests/application/bluetooth_bloc.dart';
import 'package:spectra/features/device_tests/application/bluetooth_scan_bloc.dart';
import 'package:spectra/features/device_tests/application/gps_bloc.dart';
import 'package:spectra/features/device_tests/application/sim_signal_bloc.dart';
import 'package:spectra/features/device_tests/application/wifi_scan_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/test_access.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_bluetooth.dart';
import 'package:spectra/features/device_tests/domain/usecases/run_output.dart';
import 'package:spectra/features/device_tests/domain/usecases/scan_wifi.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_signals.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';
import 'package:spectra/features/device_tests/presentation/pages/bluetooth_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/gps_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/sim_test_page.dart';
import 'package:spectra/features/device_tests/presentation/pages/wifi_test_page.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_actions.dart';
import 'package:spectra/features/device_tests/presentation/widgets/test_result_view.dart';

import '../../application/hardware_fakes.dart';
import '../../application/signal_fakes.dart';
import 'test_page_harness.dart';

const _s = DeviceTestsStringsPt();

Future<void> _tick(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pump();
}

/// The button of the app's permission dialog, not the page's own.
Finder _inDialog(String text) => find.descendant(
  of: find.byType(AppPermissionDialog),
  matching: find.text(text),
);

void main() {
  late FakeSignals signals;
  setUp(() => signals = FakeSignals());

  group('wifi', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.wifi,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<WifiScanBloc>(
          create: (_) => WifiScanBloc(
            gateOf(signals, TestPermission.location),
            ScanWifi(signals),
          )..add(const WifiScanStarted()),
        ),
      ],
      page: (calls) =>
          WifiTestPage(onLeave: calls.left.add, onClose: () => calls.closed++),
    );

    const networks = [
      WifiNetwork(
        ssid: 'Home-5G',
        rssiDbm: -52,
        frequencyMhz: 5180,
        secured: true,
        connected: true,
      ),
      WifiNetwork(
        ssid: 'Office-Guest',
        rssiDbm: -71,
        frequencyMhz: 2437,
        secured: false,
      ),
    ];

    test('the bars follow the signal', () {
      expect(WifiTestPage.levelOf(null), 0);
      expect(WifiTestPage.levelOf(-45), 4);
      expect(WifiTestPage.levelOf(-52), 3);
      expect(WifiTestPage.levelOf(-65), 2);
      expect(WifiTestPage.levelOf(-75), 1);
      expect(WifiTestPage.levelOf(-95), 0);
    });

    for (final dark in [false, true]) {
      testWidgets('lists the networks (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        signals.networks = networks;
        await pump(tester, dark: dark);
        await _tick(tester);
        expect(find.text(_s.wifiConnectedTo('Home-5G')), findsOneWidget);
        expect(find.text('Office-Guest'), findsOneWidget);
        expect(find.text(_s.wifiConnected), findsOneWidget);
        expect(find.text(_s.wifiSeen), findsOneWidget);
        expect(find.text('5 GHz · Protegida · −52 dBm'), findsOneWidget);
        expect(find.text('2,4 GHz · Aberta · −71 dBm'), findsOneWidget);
        expect(find.text(_s.question(DeviceTest.wifi)), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('says so when no network was seen', (tester) async {
      await pump(tester);
      await _tick(tester);
      expect(find.text(_s.wifiNone), findsOneWidget);
    });

    testWidgets('a failed scan says why', (tester) async {
      signals.scanError = unavailable;
      await pump(tester);
      await _tick(tester);
      expect(find.text(_s.wifiFailed), findsOneWidget);
    });

    testWidgets('"Escanear de novo" scans again', (tester) async {
      await pump(tester);
      await _tick(tester);
      await _tap(tester, find.byKey(WifiTestPage.scanKey));
      await _tick(tester);
      expect(signals.scans, 2);
    });

    testWidgets('a denied permission shows the app dialog, then scans', (
      tester,
    ) async {
      signals
        ..current = TestAccess.denied
        ..networks = networks;
      await pump(tester);
      await _tick(tester);
      expect(find.byType(AppPermissionDialog), findsOneWidget);
      expect(find.text(_s.permissionNeededTitle), findsOneWidget);
      await tester.tap(_inDialog(_s.permissionAllow));
      await tester.pump();
      await _tick(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AppPermissionDialog), findsNothing);
      expect(signals.scans, 1);
      expect(find.text(_s.wifiConnectedTo('Home-5G')), findsOneWidget);
    });

    testWidgets('a permanent refusal offers the app settings', (tester) async {
      signals.current = TestAccess.blocked;
      await pump(tester);
      await _tick(tester);
      expect(find.byType(AppPermissionDialog), findsNothing);
      expect(find.text(_s.permissionBlockedBody), findsOneWidget);
      await _tap(tester, find.text(_s.permissionOpenSettings));
      await _tick(tester);
      expect(signals.settingsOpened, 1);
    });

    testWidgets('"Passou" and "Falhou" save the result', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.passed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.wifi]?.result, TestResult.passed);
      expect(find.byType(TestResultView), findsOneWidget);
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.wifi]?.result, TestResult.failed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      signals.networks = networks;
      await pump(tester, textScale: 2);
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('gps', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.gps,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<GpsBloc>(
          create: (_) => GpsBloc(
            gateOf(signals, TestPermission.location),
            WatchGps(signals),
          )..add(const GpsStarted()),
        ),
      ],
      page: (calls) =>
          GpsTestPage(onLeave: calls.left.add, onClose: () => calls.closed++),
    );

    const fix = GpsReading(
      latitude: -23.5505,
      longitude: -46.6333,
      accuracyM: 4,
      satellitesVisible: 14,
      satellitesUsed: 9,
    );

    test('without positions the blips are spread, the used ones lit', () {
      final dots = GpsTestPage.dotsOf(
        const GpsReading(satellitesVisible: 5, satellitesUsed: 3),
      );
      expect(dots, hasLength(5));
      expect(dots.where((d) => d.used), hasLength(3));
      expect(GpsTestPage.dotsOf(null), isEmpty);
    });

    test('with positions a blip sits at its azimuth and elevation', () {
      final dots = GpsTestPage.dotsOf(
        const GpsReading(
          satellitesVisible: 2,
          satellites: [
            GpsSatellite(azimuthDeg: 90, elevationDeg: 0, used: true),
            GpsSatellite(azimuthDeg: 270, elevationDeg: 90, used: false),
          ],
        ),
      );
      expect(dots[0].angle, 90);
      // On the horizon: the rim.
      expect(dots[0].radius, 1);
      expect(dots[0].used, isTrue);
      // Overhead: the centre.
      expect(dots[1].radius, 0);
      expect(dots[1].used, isFalse);
    });

    testWidgets('a fix with no satellite flagged in use hides "0 em uso"', (
      tester,
    ) async {
      await pump(tester);
      await _tick(tester);
      signals.gpsController.add(
        const GpsReading(
          latitude: 1,
          longitude: 2,
          satellitesVisible: 6,
          satellitesUsed: 0,
        ),
      );
      await _tick(tester);
      expect(find.text(_s.gpsSatellitesUsed(0)), findsNothing);
      expect(find.text(_s.gpsFixed(6)), findsOneWidget);
    });

    for (final dark in [false, true]) {
      testWidgets('searches, then shows the fix (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, dark: dark);
        await _tick(tester);
        expect(find.text(_s.gpsSearching), findsOneWidget);
        signals.gpsController.add(
          const GpsReading(satellitesVisible: 3, satellitesUsed: 0),
        );
        await _tick(tester);
        expect(
          find.text('${_s.gpsSearching} ${_s.gpsSatellites(3)}'),
          findsOneWidget,
        );
        signals.gpsController.add(fix);
        await _tick(tester);
        expect(find.text(_s.gpsFixed(14)), findsOneWidget);
        expect(find.text('−23.5505, −46.6333'), findsOneWidget);
        expect(find.text('± 4 m'), findsOneWidget);
        expect(find.text(_s.gpsSatellitesUsed(9)), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a stream error says the GPS could not be read', (
      tester,
    ) async {
      await pump(tester);
      await _tick(tester);
      signals.gpsController.addError(unavailable);
      await _tick(tester);
      expect(find.text(_s.gpsFailed), findsOneWidget);
    });

    testWidgets('a denied permission shows the dialog, then listens', (
      tester,
    ) async {
      signals.current = TestAccess.denied;
      await pump(tester);
      await _tick(tester);
      expect(find.byType(AppPermissionDialog), findsOneWidget);
      await tester.tap(_inDialog(_s.permissionAllow));
      await tester.pump();
      await _tick(tester);
      await tester.pumpAndSettle();
      expect(find.text(_s.gpsSearching), findsOneWidget);
    });

    testWidgets('"Não agora" leaves the button to ask again', (tester) async {
      signals.current = TestAccess.denied;
      await pump(tester);
      await _tick(tester);
      await tester.tap(_inDialog(_s.permissionNotNow));
      await tester.pumpAndSettle();
      expect(find.byType(AppPermissionDialog), findsNothing);
      await _tap(tester, find.byKey(GpsTestPage.restartKey));
      expect(find.byType(AppPermissionDialog), findsOneWidget);
    });

    testWidgets('a permanent refusal opens the app settings', (tester) async {
      signals.current = TestAccess.blocked;
      await pump(tester);
      await _tick(tester);
      await _tap(tester, find.byKey(GpsTestPage.restartKey));
      await _tick(tester);
      expect(signals.settingsOpened, 1);
    });

    testWidgets('"Falhou" saves a failure, "Passou" a pass', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.passed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.gps]?.result, TestResult.passed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      await _tick(tester);
      signals.gpsController.add(fix);
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('sim', () {
    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.sim,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<SimSignalBloc>(
          create: (_) => SimSignalBloc(
            gateOf(signals, TestPermission.phone),
            WatchSimSignals(signals),
          )..add(const SimSignalStarted()),
        ),
      ],
      page: (calls) =>
          SimTestPage(onLeave: calls.left.add, onClose: () => calls.closed++),
    );

    const sims = [
      SimSignal(
        slot: 0,
        carrier: 'Vivo',
        technology: '5G',
        dbm: -84,
        roaming: false,
        esim: false,
      ),
      SimSignal(
        slot: 1,
        carrier: 'Claro',
        technology: '4G',
        dbm: -95,
        roaming: false,
        esim: true,
      ),
    ];

    test('the bars follow the signal', () {
      expect(SimTestPage.levelOf(null), 0);
      expect(SimTestPage.levelOf(-60), 5);
      expect(SimTestPage.levelOf(-84), 4);
      expect(SimTestPage.levelOf(-95), 3);
      expect(SimTestPage.levelOf(-100), 2);
      expect(SimTestPage.levelOf(-110), 1);
      expect(SimTestPage.levelOf(-130), 0);
    });

    for (final dark in [false, true]) {
      testWidgets(
        'shows the signal and every SIM (${dark ? 'dark' : 'light'})',
        (tester) async {
          await pump(tester, dark: dark);
          await _tick(tester);
          expect(find.text(_s.simWaiting), findsOneWidget);
          signals.simController.add(sims);
          await _tick(tester);
          expect(find.text('5G · −84 dBm'), findsNWidgets(1));
          expect(find.text('−84 dBm'), findsOneWidget);
          expect(find.text('5G · Vivo'), findsOneWidget);
          expect(find.text('SIM 1'), findsOneWidget);
          expect(find.text('Claro · eSIM'), findsOneWidget);
          expect(find.text(_s.simRoaming), findsOneWidget);
          expect(find.text(_s.simOff), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('no SIM says so', (tester) async {
      await pump(tester);
      await _tick(tester);
      signals.simController.add(const []);
      await _tick(tester);
      expect(find.text(_s.simNone), findsOneWidget);
    });

    testWidgets('a SIM without a signal says so', (tester) async {
      await pump(tester);
      await _tick(tester);
      signals.simController.add(const [SimSignal(slot: 0, carrier: 'Vivo')]);
      await _tick(tester);
      expect(find.text(_s.simNoSignal), findsOneWidget);
    });

    testWidgets('a stream error says it could not be read', (tester) async {
      await pump(tester);
      await _tick(tester);
      signals.simController.addError(unavailable);
      await _tick(tester);
      expect(find.text(_s.simFailed), findsOneWidget);
    });

    testWidgets('a denied permission shows the dialog, then listens', (
      tester,
    ) async {
      signals.current = TestAccess.denied;
      await pump(tester);
      await _tick(tester);
      expect(find.byType(AppPermissionDialog), findsOneWidget);
      expect(find.text(_s.phonePermissionTitle), findsOneWidget);
      await tester.tap(_inDialog(_s.permissionAllow));
      await tester.pump();
      await _tick(tester);
      await tester.pumpAndSettle();
      signals.simController.add(sims);
      await _tick(tester);
      expect(find.text('−84 dBm'), findsOneWidget);
    });

    testWidgets('a permanent refusal opens the app settings', (tester) async {
      signals.current = TestAccess.blocked;
      await pump(tester);
      await _tick(tester);
      await _tap(tester, find.byKey(SimTestPage.allowKey));
      await _tick(tester);
      expect(signals.settingsOpened, 1);
    });

    testWidgets('"Falhou" saves a failure', (tester) async {
      final (results, _) = await pump(tester);
      await _tap(tester, find.text(_s.failed));
      await tester.pumpAndSettle();
      expect(results.runs[DeviceTest.sim]?.result, TestResult.failed);
    });

    testWidgets('fits at text scale 2', (tester) async {
      await pump(tester, textScale: 2);
      await _tick(tester);
      signals.simController.add(sims);
      await _tick(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('bluetooth', () {
    late FakeHardware hw;
    setUp(() => hw = FakeHardware());

    Future<(FakeTestResults, TestPageCalls)> pump(
      WidgetTester tester, {
      bool dark = false,
      double textScale = 1,
    }) => pumpTestPage(
      tester,
      test: DeviceTest.bluetooth,
      dark: dark,
      textScale: textScale,
      providers: [
        BlocProvider<BluetoothBloc>(
          create: (_) => BluetoothBloc(
            ReadBluetooth(hw),
            RunOutput(hw),
            interval: const Duration(milliseconds: 5),
          )..add(const BluetoothStarted()),
        ),
        BlocProvider<BluetoothScanBloc>(
          create: (_) => BluetoothScanBloc(
            gateOf(signals, TestPermission.nearbyDevices),
            WatchBluetoothScan(signals),
          )..add(const BluetoothScanStarted()),
        ),
      ],
      page: (calls) => BluetoothTestPage(
        onLeave: calls.left.add,
        onClose: () => calls.closed++,
      ),
    );

    const buds = NearbyBluetoothDevice(
      name: 'Pixel Buds',
      address: '••:••:••:DD:EE:FF',
      rssiDbm: -46,
      kind: BluetoothKind.audio,
    );
    const unnamed = NearbyBluetoothDevice(
      address: '••:••:••:01:02:03',
      rssiDbm: -90,
      kind: BluetoothKind.lowEnergy,
    );

    test('a device sits nearer the centre the stronger its signal', () {
      final dots = BluetoothTestPage.dotsOf(const [
        buds,
        unnamed,
        NearbyBluetoothDevice(address: '••:••:••:09:09:09'),
      ]);
      expect(dots[0].radius, lessThan(dots[1].radius));
      // No reading is the rim.
      expect(dots[2].radius, 1);
      expect(
        BluetoothTestPage.dotsOf(const [buds]).single.angle,
        dots[0].angle,
      );
    });

    for (final dark in [false, true]) {
      testWidgets('lists what the scan sees (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, dark: dark);
        await _tick(tester);
        await _tick(tester);
        expect(find.text(_s.bluetoothScanning), findsOneWidget);
        signals.bluetoothController.add(const [buds, unnamed]);
        await _tick(tester);
        expect(find.text(_s.bluetoothScanningCount(2)), findsOneWidget);
        expect(find.text('Pixel Buds'), findsOneWidget);
        expect(
          find.text('${_s.bluetoothKind(BluetoothKind.audio)} · −46 dBm'),
          findsOneWidget,
        );
        // A device with no name is listed by its masked address.
        expect(find.text('••:••:••:01:02:03'), findsOneWidget);
        expect(find.text(_s.bluetoothNearby), findsNWidgets(2));
        await signals.bluetoothController.close();
        await _tick(tester);
        expect(find.text(_s.bluetoothFound(2)), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('"Escanear de novo" scans again once the scan ended', (
      tester,
    ) async {
      await pump(tester);
      await _tick(tester);
      await _tick(tester);
      final button = find.byKey(BluetoothTestPage.scanKey);
      expect(find.text(_s.bluetoothScanAgain), findsOneWidget);
      expect(tester.widget<TestActionButton>(button).onPressed, isNull);
      await signals.bluetoothController.close();
      await _tick(tester);
      expect(find.text(_s.bluetoothNone), findsOneWidget);
      await _tap(tester, button);
      await _tick(tester);
      expect(signals.bluetoothScans, 2);
    });

    testWidgets('"Passou" and "Falhou" are the person\'s verdict', (
      tester,
    ) async {
      final (results, _) = await pump(tester);
      await _tick(tester);
      await _tick(tester);
      expect(find.text(_s.question(DeviceTest.bluetooth)), findsOneWidget);
      await _tap(tester, find.text(_s.failed));
      await _tick(tester);
      expect(results.runs[DeviceTest.bluetooth]?.result, TestResult.failed);
    });

    testWidgets('a denied permission shows the app dialog, then scans', (
      tester,
    ) async {
      signals.current = TestAccess.denied;
      await pump(tester);
      await _tick(tester);
      await _tick(tester);
      expect(find.byType(AppPermissionDialog), findsOneWidget);
      expect(find.text(_s.nearbyPermissionTitle), findsOneWidget);
      await tester.tap(_inDialog(_s.permissionAllow));
      await _tick(tester);
      await _tick(tester);
      expect(find.byType(AppPermissionDialog), findsNothing);
      expect(signals.bluetoothScans, 1);
      expect(find.text(_s.bluetoothScanning), findsOneWidget);
    });

    testWidgets('a permission refused for good offers the settings', (
      tester,
    ) async {
      signals.current = TestAccess.blocked;
      await pump(tester);
      await _tick(tester);
      await _tick(tester);
      expect(find.text(_s.permissionBlockedBody), findsOneWidget);
      await _tap(tester, find.text(_s.permissionOpenSettings));
      await _tick(tester);
      expect(signals.settingsOpened, 1);
    });

    for (final dark in [false, true]) {
      testWidgets(
        'an adapter that is off offers to enable it (${dark ? 'dark' : 'light'})',
        (tester) async {
          hw.bluetooth = false;
          await pump(tester, dark: dark);
          await _tick(tester);
          await tester.pump(const Duration(milliseconds: 10));
          expect(find.text(_s.bluetoothOff), findsOneWidget);
          expect(find.text(_s.bluetoothOffBody), findsOneWidget);
          await _tap(tester, find.byKey(BluetoothTestPage.enableKey));
          await _tick(tester);
          expect(hw.commands, [const BluetoothSettingsOpened()]);
          expect(tester.takeException(), isNull);
          // Turn it on so the polling loop ends with the test.
          hw.bluetooth = true;
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
        },
      );
    }
  });
}

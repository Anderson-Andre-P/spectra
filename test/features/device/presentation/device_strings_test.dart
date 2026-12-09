import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/domain/entities/device_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_en.dart';
import 'package:spectra/features/device/presentation/device_strings_es.dart';
import 'package:spectra/features/device/presentation/pages/cpu_page.dart';
import 'package:spectra/features/device/presentation/pages/overview_page.dart';

import '../../../helpers/pump_section.dart';

/// Every member of [s], called with sample arguments.
List<String> _everyMember(DeviceStrings s) => [
  s.yes,
  s.no,
  s.supported,
  s.notSupported,
  s.enabled,
  s.disabled,
  s.retry,
  s.errorTitle,
  s.noReading,
  s.yourDevice,
  s.ram('x'),
  s.api(2),
  s.android('x'),
  s.cores(2),
  s.homeSubtitle('x', 'x', 'x'),
  s.cpu,
  s.gpu,
  s.ramLabel,
  s.battery,
  s.temperature,
  s.storage,
  s.ofTotal('x'),
  s.hardwareTitle,
  s.memory,
  s.display,
  s.camera,
  s.thermal,
  s.cpuCores,
  s.sensors,
  s.systemTitle,
  s.chipset,
  s.architecture,
  s.coresLabel,
  s.governor,
  s.frequency,
  s.abis,
  s.cpuUsageChart,
  s.perCoreFrequency,
  s.seeAllCores(2),
  s.bit64,
  s.bit32,
  s.coreName(2, 'x'),
  s.coreOffline,
  s.usage,
  s.renderer,
  s.vendor,
  s.openGl,
  s.vulkan,
  s.glExtensions,
  s.gpuUsageChart,
  s.maxFrequency('x'),
  s.swap,
  s.totalRam,
  s.inUse,
  s.cached,
  s.available,
  s.perAppLimit,
  s.type,
  s.speed,
  s.jvmHeap,
  s.used,
  s.free,
  s.percentAvailable('x'),
  s.fileSystem,
  s.encryption,
  s.sdCard,
  s.notAvailable,
  s.level,
  s.health,
  s.voltage,
  s.current,
  s.power,
  s.currentCapacity,
  s.designCapacity,
  s.technology,
  s.cycles,
  s.charging,
  s.discharging,
  s.full,
  s.notCharging,
  s.unknown,
  s.healthValue('x', 'x'),
  s.healthGood,
  s.healthOverheat,
  s.healthDead,
  s.healthOverVoltage,
  s.healthFailure,
  s.healthCold,
  s.resolution,
  s.density,
  s.refreshRate,
  s.hdr,
  s.size,
  s.aspectRatio,
  s.colorGamut,
  s.wideGamut,
  s.standardGamut,
  s.brightness,
  s.screenTimeout,
  s.noHdr,
  s.inches('x'),
  s.main,
  s.front,
  s.back(2),
  s.maxVideo,
  s.raw,
  s.flash,
  s.camera2Api,
  s.ois,
  s.levelLegacy,
  s.levelLimited,
  s.levelFull,
  s.level3,
  s.levelExternal,
  s.surface,
  s.zone('x'),
  s.cpuTemperatureChart,
  s.thermalStatus,
  s.throttling,
  s.monitoredZones,
  s.active,
  s.inactive,
  s.thermalNone,
  s.thermalLight,
  s.thermalModerate,
  s.thermalSevere,
  s.thermalCritical,
  s.thermalEmergency,
  s.thermalShutdown,
  s.accelerometer,
  s.gyroscope,
  s.magnetometer,
  s.light,
  s.proximity,
  s.barometer,
  s.ambientTemperature,
  s.gravity,
  s.steps,
  s.totalSensors,
  s.tabSystemInfo,
  s.tabDevice,
  s.tabNetwork,
  s.tabWireless,
  s.tabApps,
  s.tabTests,
  s.androidLabel,
  s.apiLevel,
  s.securityPatch,
  s.kernel,
  s.build,
  s.bootloader,
  s.root,
  s.selinux,
  s.playServices,
  s.webView,
  s.uptime,
  s.locked,
  s.unlocked,
  s.detected,
  s.notDetected,
  s.enforcing,
  s.permissive,
  s.model,
  s.manufacturer,
  s.codename,
  s.board,
  s.hardware,
  s.brand,
  s.buildType,
  s.androidId,
  s.language,
  s.timeZone,
  s.wifi,
  s.cellular,
  s.network,
  s.signal,
  s.linkSpeed,
  s.standard,
  s.localIp,
  s.dns,
  s.carrier,
  s.notConnected,
  s.signalExcellent,
  s.signalGood,
  s.signalFair,
  s.signalPoor,
  s.channelOf('x', 2),
  s.bluetooth,
  s.nfc,
  s.uwb,
  s.gnss,
  s.usb,
  s.sim,
  s.wifiDirect,
  s.infrared,
  s.usbHost,
  s.usbAccessory,
  s.simSlots(2, true),
  s.appsEmptyTitle,
  s.appsEmptyMessage,
  s.appSubtitle('x', 2, 'x'),
  s.testDisplay,
  s.testMultitouch,
  s.testFlashlight,
  s.testLoudspeaker,
  s.testMicrophone,
  s.testProximity,
  s.testLightSensor,
  s.testVibration,
  s.testFingerprint,
  s.testVolumeButtons,
  s.passed,
  s.missing,
  s.notTested,
  s.points(2),
];

class _FixedCpu implements UseCase<CpuInfo, NoParams> {
  @override
  Future<Result<CpuInfo>> call(NoParams params) async => const Success(
    CpuInfo(
      chipset: 'Tensor G3',
      coreCount: 1,
      cores: [CpuCore(index: 0, maxKhz: 2910000, curKhz: 2910000)],
    ),
  );
}

const _overview = DeviceOverview(
  device: DeviceInfo(model: 'Pixel 8 Pro'),
  memory: MemoryInfo(totalBytes: 11200000000, availableBytes: 6000000000),
  storage: StorageInfo(totalBytes: 240000000000, freeBytes: 98000000000),
);

void main() {
  group('every member has text', () {
    test('spanish', () {
      final all = _everyMember(const DeviceStringsEs());
      expect(all, hasLength(215));
      expect(all.where((t) => t.trim().isEmpty), isEmpty);
    });

    test('english', () {
      final all = _everyMember(const DeviceStringsEn());
      expect(all, hasLength(215));
      expect(all.where((t) => t.trim().isEmpty), isEmpty);
    });
  });

  group('spanish', () {
    const es = Locale('es');

    test('has the phone-spec wording', () {
      expect(const DeviceStringsEs().notSupported, 'No compatible');
      expect(const DeviceStringsEs().health, 'Salud de la batería');
    });

    test('keeps the plural right', () {
      expect(const DeviceStringsEs().cores(1), '1 núcleo');
      expect(const DeviceStringsEs().cores(2), '2 núcleos');
      expect(const DeviceStringsEs().simSlots(1, false), '1 SIM');
      expect(const DeviceStringsEs().simSlots(2, false), '2 SIM');
      expect(const DeviceStringsEs().points(1), '1 punto');
      expect(const DeviceStringsEs().points(3), '3 puntos');
    });

    testWidgets('the overview speaks spanish and formats numbers in it', (
      tester,
    ) async {
      await pumpSection<DeviceOverview>(
        tester,
        _overview,
        OverviewPage(onOpenSettings: () {}),
        locale: es,
      );
      expect(find.text('BATERÍA'), findsWidgets);
      expect(find.text('ALMACENAMIENTO'), findsWidgets);
      expect(find.text('5,2 GB', findRichText: true), findsOneWidget);
    });
  });

  group('english', () {
    const en = Locale('en', 'US');

    test('picks the english strings for an en-US context', () {
      expect(const DeviceStringsEn().notSupported, 'Not supported');
      expect(const DeviceStringsEn().health, 'Battery health');
    });

    test('keeps the plural right', () {
      expect(const DeviceStringsEn().cores(1), '1 core');
      expect(const DeviceStringsEn().cores(2), '2 cores');
      expect(const DeviceStringsEn().simSlots(1, false), '1 SIM');
      expect(const DeviceStringsEn().simSlots(2, false), '2 SIMs');
      expect(const DeviceStringsEn().points(1), '1 point');
      expect(const DeviceStringsEn().points(3), '3 points');
    });

    testWidgets('the overview speaks english and formats numbers in it', (
      tester,
    ) async {
      await pumpSection<DeviceOverview>(
        tester,
        _overview,
        OverviewPage(onOpenSettings: () {}),
        locale: en,
      );
      expect(find.text('BATTERY'), findsWidgets);
      expect(find.text('STORAGE'), findsWidgets);
      expect(find.text('5.2 GB', findRichText: true), findsOneWidget);
    });
  });

  testWidgets('switching the language re-renders an open page', (tester) async {
    final locale = ValueNotifier(const Locale('pt', 'BR'));
    addTearDown(locale.dispose);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, value, _) => MaterialApp(
          theme: AppTheme.light(),
          locale: value,
          supportedLocales: AppLanguage.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: BlocProvider(
            create: (_) =>
                SectionBloc<CpuInfo>(_FixedCpu())..add(const SectionStarted()),
            child: CpuPage(onBack: () {}, onOpenCores: () {}),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Frequência por núcleo'), findsOneWidget);
    expect(find.text('Frequency per core'), findsNothing);

    locale.value = const Locale('en', 'US');
    await tester.pump();
    await tester.pump();

    expect(find.text('Frequency per core'), findsOneWidget);
    expect(find.text('Frequência por núcleo'), findsNothing);
  });
}

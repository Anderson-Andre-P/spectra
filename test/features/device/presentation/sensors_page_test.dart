import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/widgets/app_hero_card.dart';
import 'package:spectra/core/widgets/app_sparkline.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/sensors_bloc.dart';
import 'package:spectra/features/device/domain/entities/sensors_info.dart';
import 'package:spectra/features/device/domain/repositories/device_repository.dart';
import 'package:spectra/features/device/domain/usecases/watch_sensors.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/sensors_page.dart';
import 'package:spectra/features/device/presentation/widgets/sensor_row.dart';

import '../../../helpers/pump_app.dart';

class _Info implements UseCase<SensorsInfo, NoParams> {
  _Info(this.result);

  final Result<SensorsInfo> result;

  @override
  Future<Result<SensorsInfo>> call(NoParams params) async => result;
}

class _Repo implements DeviceRepository {
  final controller = StreamController<SensorReadings>.broadcast();

  @override
  Stream<SensorReadings> watchSensors() => controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  setUp(() => Intl.defaultLocale = 'pt_BR');
  tearDown(() => Intl.defaultLocale = null);

  test('formats a reading with its unit', () {
    expect(
      SensorsPage.reading([0.02, 0.12, 9.81], 'm/s²', 2),
      '0,02 · 0,12 · 9,81 m/s²',
    );
    expect(SensorsPage.reading([4182], '', 0), '4.182');
    expect(SensorsPage.reading(null, 'lx', 0), DeviceStrings.unavailable);
    expect(SensorsPage.reading([], 'lx', 0), DeviceStrings.unavailable);
  });

  test('lists only the sensors the phone has, in the page order', () {
    final found = SensorsPage.available(
      const DeviceStringsPt(),
      const SensorsInfo(total: 58, available: ['light', 'gyroscope']),
    );
    expect(found.map((n) => n.key), ['gyroscope', 'light']);
    expect(found.map((n) => n.label), [
      const DeviceStringsPt().gyroscope,
      const DeviceStringsPt().light,
    ]);
  });

  for (final dark in [false, true]) {
    testWidgets('sensors follow the live values (${dark ? 'dark' : 'light'})', (
      tester,
    ) async {
      final repo = _Repo();
      addTearDown(repo.controller.close);
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          home: BlocProvider(
            create: (_) => SensorsBloc(
              _Info(const Success(SensorsInfo(total: 2, available: ['light']))),
              WatchSensors(repo),
            )..add(const SensorsStarted()),
            child: const SensorsPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text(DeviceStrings.unavailable), findsOneWidget);

      repo.controller.add(
        const SensorReadings({
          'light': [320],
        }),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('320 lx'), findsOneWidget);
      expect(find.byType(AppSparkline), findsNothing);

      // A second reading is enough to draw a line.
      repo.controller.add(
        const SensorReadings({
          'light': [340],
        }),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('340 lx'), findsOneWidget);
      expect(find.byType(AppSparkline), findsOneWidget);
    });

    testWidgets(
      'sensors count what the phone has (${dark ? 'dark' : 'light'})',
      (tester) async {
        final repo = _Repo();
        addTearDown(repo.controller.close);
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            locale: const Locale('pt', 'BR'),
            supportedLocales: AppLanguage.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: BlocProvider(
              create: (_) => SensorsBloc(
                _Info(
                  const Success(
                    SensorsInfo(total: 58, available: ['light', 'gyroscope']),
                  ),
                ),
                WatchSensors(repo),
              )..add(const SensorsStarted()),
              child: const SensorsPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        const s = DeviceStringsPt();
        expect(find.byType(AppHeroCard), findsOneWidget);
        expect(find.text('58'), findsOneWidget);
        expect(
          find.text('${s.gyroscope} · ${s.light} ${s.andMore}'.toLowerCase()),
          findsOneWidget,
        );
        expect(find.byType(SensorRow), findsNWidgets(2));
        expect(find.text('m/s²'), findsNothing);
        expect(find.text('rad/s'), findsOneWidget);
      },
    );
  }

  testBothThemes('shows the retry state when the sensors cannot be listed', (
    tester,
    dark,
  ) async {
    final repo = _Repo();
    addTearDown(repo.controller.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: BlocProvider(
          create: (_) => SensorsBloc(
            _Info(const ResultFailure(UnavailableFailure())),
            WatchSensors(repo),
          )..add(const SensorsStarted()),
          child: const SensorsPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text(const DeviceStringsPt().retry), findsOneWidget);
  });
}

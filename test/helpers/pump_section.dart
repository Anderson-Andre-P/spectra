import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/dashboard_bloc.dart';
import 'package:spectra/features/device/application/section_bloc.dart';

class _MockDashboardBloc extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

DashboardBloc _dashboardBloc(DashboardState state) {
  final bloc = _MockDashboardBloc();
  whenListen(bloc, const Stream<DashboardState>.empty(), initialState: state);
  return bloc;
}

class _Fixed<T> implements UseCase<T, NoParams> {
  _Fixed(this.value);

  final T value;

  @override
  Future<Result<T>> call(NoParams params) async => Success(value);
}

/// Pumps [page] with a [SectionBloc<T>] that has read [data] once.
/// [history] is not plotted by the fake: use [sample] to feed it. The
/// shell's [DashboardBloc] is provided too, in [dashboard] (empty by
/// default), for a page that reads the Home's readings.
Future<void> pumpSection<T>(
  WidgetTester tester,
  T data,
  Widget page, {
  bool dark = false,
  Locale locale = const Locale('pt', 'BR'),
  double? Function(T)? sample,
  List<double? Function(T)> lanes = const [],
  Duration? interval,
  DashboardState dashboard = const DashboardState(),
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  Intl.defaultLocale = AppLanguage.fromLocale(locale).intlName;
  addTearDown(() => Intl.defaultLocale = null);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      locale: locale,
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: BlocProvider<DashboardBloc>.value(
        value: _dashboardBloc(dashboard),
        child: BlocProvider(
          create: (_) => SectionBloc<T>(
            _Fixed(data),
            sample: sample,
            lanes: lanes,
            interval: interval,
          )..add(const SectionStarted()),
          child: page,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

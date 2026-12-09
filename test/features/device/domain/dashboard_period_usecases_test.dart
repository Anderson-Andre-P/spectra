import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';
import 'package:spectra/features/device/domain/repositories/dashboard_prefs_repository.dart';
import 'package:spectra/features/device/domain/usecases/read_dashboard_period.dart';
import 'package:spectra/features/device/domain/usecases/save_dashboard_period.dart';

class _Repo implements DashboardPrefsRepository {
  _Repo({this.fail = false});

  final bool fail;
  DashboardPeriod period = DashboardPeriod.oneMinute;

  @override
  DashboardPeriod readPeriod() {
    if (fail) throw const AppException('boom');
    return period;
  }

  @override
  Future<void> savePeriod(DashboardPeriod p) async {
    if (fail) throw const AppException('boom');
    period = p;
  }
}

void main() {
  test('ReadDashboardPeriod returns the saved period', () async {
    final result = await ReadDashboardPeriod(_Repo())(const NoParams());

    expect(result, const Success(DashboardPeriod.oneMinute));
  });

  test('ReadDashboardPeriod turns a throw into a failure', () async {
    final result = await ReadDashboardPeriod(_Repo(fail: true))(
      const NoParams(),
    );

    expect(result, isA<ResultFailure<DashboardPeriod>>());
  });

  test('SaveDashboardPeriod saves the period', () async {
    final repo = _Repo();

    final result = await SaveDashboardPeriod(repo)(DashboardPeriod.oneHour);

    expect(result, isA<Success<void>>());
    expect(repo.period, DashboardPeriod.oneHour);
  });

  test('SaveDashboardPeriod turns a throw into a failure', () async {
    final result = await SaveDashboardPeriod(_Repo(fail: true))(
      DashboardPeriod.oneHour,
    );

    expect(result, isA<ResultFailure<void>>());
  });
}

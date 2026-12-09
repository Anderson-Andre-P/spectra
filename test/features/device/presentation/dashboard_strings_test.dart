import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';
import 'package:spectra/features/device/presentation/dashboard_strings.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_en.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_es.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_pt.dart';

void main() {
  test('labels the four periods and the start of the axis', () {
    expect(DashboardPeriod.values.map(DashboardStrings.period), [
      '1 min',
      '5 min',
      '30 min',
      '1 h',
    ]);
    expect(DashboardStrings.ago(DashboardPeriod.fiveMinutes), '−5 min');
    expect(DashboardStrings.ago(DashboardPeriod.oneHour), '−1 h');
  });

  test('writes the frame 30 copy in pt-BR', () {
    const s = DashboardStringsPt();
    expect(s.now, 'agora');
    expect(s.collecting, 'Coletando dados…');
    expect(s.unavailableHere, 'Indisponível neste aparelho');
    expect(s.internalStorage, 'Interno');
    expect(s.noSdCard, 'Sem cartão SD');
    expect(s.range('19 %', '51 %'), 'mín. 19 % · máx. 51 %');
    expect(s.storageCaption('256 GB', '114 GB'), 'de 256 GB · 114 GB livres');
    expect(
      s.chartSemantics('CPU', '37 %', DashboardPeriod.fiveMinutes),
      'CPU, 37 %, últimos 5 min',
    );
  });

  test('has every line in english and spanish', () {
    for (final s in const <DashboardStrings>[
      DashboardStringsEn(),
      DashboardStringsEs(),
    ]) {
      final lines = [
        s.now,
        s.collecting,
        s.unavailableHere,
        s.range('a', 'b'),
        s.storageCaption('a', 'b'),
        s.internalStorage,
        s.noSdCard,
        s.chartSemantics('a', 'b', DashboardPeriod.oneHour),
      ];
      expect(lines.every((l) => l.isNotEmpty), isTrue);
      expect(lines, isNot(contains('Coletando dados…')));
    }
    expect(const DashboardStringsEn().collecting, 'Collecting data…');
    expect(const DashboardStringsEs().now, 'ahora');
    expect(
      const DashboardStringsEn().unavailableHere,
      'Not available on this device',
    );
    expect(
      const DashboardStringsEs().unavailableHere,
      'No disponible en este dispositivo',
    );
  });
}

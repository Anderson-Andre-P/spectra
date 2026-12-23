import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_en.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_es.dart';
import 'package:spectra/features/device_tests/presentation/device_tests_strings_pt.dart';

void main() {
  const all = <DeviceTestsStrings>[
    DeviceTestsStringsPt(),
    DeviceTestsStringsEn(),
    DeviceTestsStringsEs(),
  ];
  const pt = DeviceTestsStringsPt();
  const en = DeviceTestsStringsEn();
  final now = DateTime(2026, 12, 9, 15, 0);

  test(
    'every test and group has a name and an instruction in each language',
    () {
      for (final s in all) {
        for (final t in DeviceTest.values) {
          expect(s.name(t), isNotEmpty, reason: '$t');
          expect(s.instruction(t), isNotEmpty, reason: '$t');
          if (t.kind == TestKind.confirm || t == DeviceTest.microphone) {
            expect(s.question(t), isNotEmpty, reason: '$t');
          }
        }
        for (final g in TestGroup.values) {
          expect(s.group(g), isNotEmpty, reason: '$g');
        }
        expect(s.failed, isNotEmpty);
      }
    },
  );

  test('pt copy follows the frames', () {
    expect(pt.name(DeviceTest.volumeDown), 'Volume −');
    expect(pt.group(TestGroup.connectivity), 'Conectividade');
    expect(pt.touchProgress(24, 48), '24 de 48 áreas tocadas');
    expect(pt.recording(2), 'Gravando… 0:02 de 0:03');
    expect(pt.micLevel(68, aboveMinimum: true), 'Nível 68 % · acima do mínimo');
    expect(pt.chargingValues(1.8, 9, 82), '1,8 A · 9 V · 82 %');
    expect(pt.accelValue(-1.4), '−1,4 m/s²');
    expect(
      pt.shortcutSubtitle(7, 16),
      'Tela, som, sensores, botões e mais · 7 de 16 passaram',
    );
  });

  test('the list hero and the shortcut copy', () {
    expect(pt.summaryHeadline(6, 23), '6 de 23 passaram');
    expect(
      pt.summaryDetail(
        failed: 2,
        last: DateTime(2026, 12, 9, 14, 35),
        now: DateTime(2026, 12, 9, 15),
      ),
      '2 falharam · último teste hoje, 14:35',
    );
    expect(pt.summaryDetail(failed: 0, now: DateTime(2026, 12, 9)), isNull);
    for (final s in all) {
      expect(s.testsOverline, isNotEmpty);
      expect(s.testPill, isNotEmpty);
      expect(s.shortcutOverline, isNotEmpty);
      expect(s.summaryHeadline(6, 23), contains('23'));
    }
  });

  test('every language has the copy of the stage screens', () {
    for (final s in all) {
      for (final text in [
        s.torchTurnOn,
        s.torchTurnOff,
        s.toneIdle,
        s.tonePlay,
        s.toneStop,
        s.vibrationIdle,
        s.vibrate,
        s.vibrationLength,
        s.micIdle,
        s.micRecord,
        s.micDone,
        s.lightDark,
        s.lightBright,
        s.lightScaleMax,
        s.lightDone,
        s.proximityCover,
        s.proximityDone,
        s.accelTilt,
        s.accelDone,
        s.axesTitle,
        s.chargerConnected,
        s.chargerRemoved,
        s.chargingDone,
        s.fingerprintIdle,
        s.fingerprintScanning,
        s.fingerprintRecognized,
        s.fingerprintRejected,
        s.fingerprintScan,
        s.volumePress,
        s.volumeWaiting,
        s.volumeUpGlyph,
        s.volumeDownGlyph,
      ]) {
        expect(text, isNotEmpty);
      }
    }
  });

  test('tests list error and shortcut description', () {
    expect(pt.shortcutDescription, 'Tela, som, sensores, botões e mais');
    expect(pt.listErrorTitle, 'Não foi possível ler os testes');
    expect(pt.tryAgain, 'Tentar de novo');
    for (final s in all) {
      expect(s.shortcutSubtitle(7, 16), startsWith(s.shortcutDescription));
      expect(s.listErrorTitle, isNotEmpty);
      expect(s.tryAgain, isNotEmpty);
    }
  });

  test('call speaker name, headphones notice and volume mark', () {
    expect(pt.name(DeviceTest.earpiece), 'Alto-falante de ligação');
    expect(en.name(DeviceTest.earpiece), 'Call speaker');
    expect(
      const DeviceTestsStringsEs().name(DeviceTest.earpiece),
      'Altavoz de llamada',
    );
    for (final s in all) {
      expect(s.headphonesNotice, isNotEmpty);
      expect(s.volumeDetected, endsWith('✓'));
    }
    expect(
      pt.headphonesNotice,
      'Remova o fone de ouvido para fazer este teste',
    );
  });

  test('toques is singular for one and plural for two', () {
    expect(pt.touches(1), '1 toque');
    expect(pt.touches(2), '2 toques');
    expect(en.touches(1), '1 touch');
    expect(en.touches(3), '3 touches');
  });

  test('the multitouch line drops the limit the phone does not report', () {
    expect(
      pt.multitouchLimits(2, 10),
      'Mínimo 2 · este aparelho aceita até 10',
    );
    expect(pt.multitouchLimits(2, null), 'Mínimo 2');
    expect(en.multitouchLimits(2, null), 'Minimum 2');
    expect(const DeviceTestsStringsEs().multitouchLimits(2, null), 'Mínimo 2');
  });

  test('dates read today, yesterday and older in pt and en', () {
    final today = DateTime(2026, 12, 9, 14, 32);
    final yesterday = DateTime(2026, 12, 8, 14, 32);
    final older = DateTime(2026, 12, 2, 9, 5);
    expect(pt.runDate(today, now), 'Hoje, 14:32');
    expect(pt.runDate(yesterday, now), 'Ontem, 14:32');
    expect(pt.runDate(older, now), '2 de dez., 09:05');
    expect(en.runDate(today, now), 'Today, 14:32');
    expect(en.runDate(yesterday, now), 'Yesterday, 14:32');
    expect(en.runDate(older, now), 'Dec 2, 09:05');
    expect(pt.testedChip(today, now, 8, 16), 'Testado hoje às 14:32 · 8 de 16');
  });

  test('yesterday and today stay apart across a daylight saving change', () {
    // 2026-03-08 is 23 hours long in the US, so the local midnights of
    // Mar 8 and Mar 9 are less than 24 hours apart.
    final at = DateTime(2026, 3, 8, 12, 0);
    final later = DateTime(2026, 3, 9, 12, 0);
    expect(pt.runDate(at, later), 'Ontem, 12:00');
    expect(DeviceTestsStrings.dayOffset(at, later), 1);
    expect(DeviceTestsStrings.dayOffset(DateTime(2026, 3, 7, 23), later), 2);
  });

  test('summary drops the failure part and the date when there are none', () {
    expect(
      pt.summaryLine(
        passed: 10,
        available: 16,
        failed: 2,
        last: DateTime(2026, 12, 9, 14, 35),
        now: now,
      ),
      '10 de 16 passaram · 2 falharam · último teste hoje, 14:35',
    );
    expect(
      pt.summaryLine(passed: 0, available: 15, failed: 0, now: now),
      '0 de 15 passaram',
    );
  });

  test('badge and row detail', () {
    expect(pt.badge(TestResult.passed), 'Passou');
    expect(pt.badge(TestResult.failed), 'Falhou');
    expect(pt.badge(TestResult.skipped), 'Não testado');
    expect(pt.badge(null), 'Não testado');
    expect(pt.rowDetail(null, now), 'Ainda não testado');
  });

  test('result copy: specific ones stay, the rest is generic', () {
    expect(
      pt.resultTitle(DeviceTest.display, TestResult.passed),
      'Tela passou',
    );
    expect(
      pt.resultBody(DeviceTest.microphone, TestResult.failed),
      startsWith('Nenhum som foi captado'),
    );
    expect(
      pt.resultBody(DeviceTest.bluetooth, TestResult.passed),
      'Tudo certo neste teste.',
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/utils/text_fold.dart';

void main() {
  group('foldText', () {
    test('lower-cases', () => expect(foldText('Wi-Fi ABC'), 'wi-fi abc'));

    test('removes Latin accents', () {
      expect(foldText('permissão'), 'permissao');
      expect(foldText('Ação à é ü ñ ç Ö'), 'acao a e u n c o');
    });

    test('leaves other characters alone', () {
      expect(foldText('“—” 5G'), '“—” 5g');
      expect(foldText(''), '');
    });
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/application/hardware_search_bloc.dart';

void main() {
  blocTest<HardwareSearchBloc, HardwareSearchState>(
    'the button opens the field and, pressed again, closes it and clears it',
    build: HardwareSearchBloc.new,
    act: (b) => b
      ..add(const HardwareSearchToggled())
      ..add(const HardwareSearchChanged('gp'))
      ..add(const HardwareSearchToggled()),
    expect: () => const [
      HardwareSearchState(open: true),
      HardwareSearchState(open: true, query: 'gp'),
      HardwareSearchState(),
    ],
  );

  test(
    'a tile stays while the field is closed or empty, or holds the query',
    () {
      expect(const HardwareSearchState().matches('GPU'), isTrue);
      expect(const HardwareSearchState(open: true).matches('GPU'), isTrue);
      const s = HardwareSearchState(open: true, query: ' gp ');
      expect(s.matches('GPU'), isTrue);
      expect(s.matches('Memória'), isFalse);
      // Case and accents do not matter.
      expect(
        const HardwareSearchState(
          open: true,
          query: 'MEMORIA',
        ).matches('Memória'),
        isTrue,
      );
      // A closed field never filters, whatever it held.
      expect(const HardwareSearchState(query: 'zzz').matches('GPU'), isTrue);
    },
  );
}

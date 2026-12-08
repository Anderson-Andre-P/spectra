import 'package:bloc_test/bloc_test.dart';
import 'package:spectra/features/device/application/tab_bloc.dart';

void main() {
  blocTest<TabBloc, int>(
    'selects a tab',
    build: TabBloc.new,
    act: (b) => b.add(const TabSelected(3)),
    expect: () => [3],
  );
}

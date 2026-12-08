import 'package:bloc_test/bloc_test.dart';
import 'package:spectra/features/splash/application/splash_bloc.dart';

void main() {
  blocTest<SplashBloc, SplashState>(
    'is done after the hold',
    build: () => SplashBloc(hold: const Duration(milliseconds: 10)),
    act: (b) => b.add(const SplashStarted()),
    wait: const Duration(milliseconds: 20),
    expect: () => [const SplashState(done: true)],
  );
}

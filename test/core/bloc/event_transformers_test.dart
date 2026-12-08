import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_app_template/core/bloc/event_transformers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// A search whose reply the test releases when it wants.
class _Query {
  _Query(this.text, this.reply);

  final String text;
  final Completer<String> reply;
}

/// Records `loading <query>` and then the reply, in the order they land.
class _SearchBloc extends Bloc<_Query, List<String>> {
  _SearchBloc([EventTransformer<_Query>? transformer]) : super(const []) {
    on<_Query>((query, emit) async {
      emit([...state, 'loading ${query.text}']);
      final reply = await query.reply.future;
      emit([...state, reply]);
    }, transformer: transformer);
  }
}

class _Tick {}

/// Counts the ticks it finished handling; each waits for [gate].
class _RefreshBloc extends Bloc<_Tick, int> {
  _RefreshBloc(this.gate) : super(0) {
    on<_Tick>((_, emit) async {
      await gate.future;
      emit(state + 1);
    }, transformer: droppable());
  }

  final Completer<void> gate;
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

/// Sends "a" then "ab", answers "ab" first and "a" last.
Future<_SearchBloc> _raceStaleReplyLast(_SearchBloc bloc) async {
  final first = _Query('a', Completer());
  final second = _Query('ab', Completer());
  bloc.add(first);
  await _flush();
  bloc.add(second);
  await _flush();
  second.reply.complete('ab done');
  await _flush();
  first.reply.complete('a done');
  await _flush();
  return bloc;
}

void main() {
  test(
    'the default (concurrent) handler lets the stale reply land last',
    () async {
      final bloc = await _raceStaleReplyLast(_SearchBloc());
      expect(bloc.state.last, 'a done');
      await bloc.close();
    },
  );

  test('restartable drops the stale reply', () async {
    final bloc = await _raceStaleReplyLast(_SearchBloc(restartable()));
    expect(bloc.state, ['loading a', 'loading ab', 'ab done']);
    await bloc.close();
  });

  blocTest<_SearchBloc, List<String>>(
    'debounceRestartable handles only the last keystroke',
    build: () =>
        _SearchBloc(debounceRestartable(const Duration(milliseconds: 300))),
    act: (bloc) => bloc
      ..add(_Query('a', Completer()..complete('a done')))
      ..add(_Query('ab', Completer()..complete('ab done'))),
    wait: const Duration(milliseconds: 350),
    expect: () => [
      ['loading ab'],
      ['loading ab', 'ab done'],
    ],
  );

  test('droppable ignores ticks while one is in flight', () async {
    final gate = Completer<void>();
    final bloc = _RefreshBloc(gate)
      ..add(_Tick())
      ..add(_Tick())
      ..add(_Tick());
    await _flush();
    gate.complete();
    await _flush();
    expect(bloc.state, 1);
    bloc.add(_Tick());
    await _flush();
    expect(bloc.state, 2);
    await bloc.close();
  });
}

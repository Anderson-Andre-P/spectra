import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/settings/application/faq_item.dart';
import 'package:spectra/features/settings/application/help_bloc.dart';
import 'package:spectra/features/settings/presentation/help_strings_en.dart';
import 'package:spectra/features/settings/presentation/help_strings_es.dart';
import 'package:spectra/features/settings/presentation/help_strings_pt.dart';

const _dash = FaqItem(
  id: 'dash',
  icon: IconData(1),
  question: 'Por que aparece “—”?',
  answer: 'O aparelho não informa o valor.',
);
const _location = FaqItem(
  id: 'location',
  icon: IconData(2),
  question: 'Por que o app pede localização?',
  answer: 'Para ler o nome da rede. É uma permissão do Android.',
);
const _phone = FaqItem(
  id: 'phone',
  icon: IconData(3),
  question: 'Por que o app pede telefone?',
  answer: 'Para o tipo de rede. Exige a PERMISSÃO de telefone.',
);
const _items = [_dash, _location, _phone];

void main() {
  HelpBloc build() => HelpBloc(_items);

  test('starts with every item visible and collapsed', () {
    final state = build().state;
    expect(state.query, '');
    expect(state.visible, _items);
    expect(state.expanded, isEmpty);
    expect(state.allExpanded, isFalse);
  });

  blocTest<HelpBloc, HelpState>(
    'a query ignores case and accents, over question and answer',
    build: build,
    act: (b) => b.add(const HelpQueryChanged('permissao')),
    verify: (b) {
      expect(b.state.query, 'permissao');
      expect(b.state.visible.map((i) => i.id), ['location', 'phone']);
    },
  );

  blocTest<HelpBloc, HelpState>(
    'a query with no match leaves nothing visible',
    build: build,
    act: (b) => b.add(const HelpQueryChanged('xyz')),
    verify: (b) {
      expect(b.state.visible, isEmpty);
      expect(b.state.allExpanded, isFalse);
    },
  );

  blocTest<HelpBloc, HelpState>(
    'clearing the query shows everything again',
    build: build,
    act: (b) => b
      ..add(const HelpQueryChanged('xyz'))
      ..add(const HelpQueryChanged('')),
    verify: (b) => expect(b.state.visible, _items),
  );

  blocTest<HelpBloc, HelpState>(
    'toggling an item expands only it, and again collapses it',
    build: build,
    act: (b) => b
      ..add(const HelpItemToggled('dash'))
      ..add(const HelpItemToggled('dash')),
    expect: () => [
      isA<HelpState>().having((s) => s.expanded, 'expanded', {'dash'}),
      isA<HelpState>().having((s) => s.expanded, 'expanded', isEmpty),
    ],
  );

  blocTest<HelpBloc, HelpState>(
    'expand all opens every visible item, a second time closes them',
    build: build,
    act: (b) => b
      ..add(const HelpExpandAllToggled())
      ..add(const HelpExpandAllToggled()),
    expect: () => [
      isA<HelpState>()
          .having((s) => s.expanded, 'expanded', {'dash', 'location', 'phone'})
          .having((s) => s.allExpanded, 'allExpanded', isTrue),
      isA<HelpState>()
          .having((s) => s.expanded, 'expanded', isEmpty)
          .having((s) => s.allExpanded, 'allExpanded', isFalse),
    ],
  );

  blocTest<HelpBloc, HelpState>(
    'expand all only touches the items the query shows',
    build: build,
    act: (b) => b
      ..add(const HelpQueryChanged('permissao'))
      ..add(const HelpExpandAllToggled()),
    verify: (b) {
      expect(b.state.expanded, {'location', 'phone'});
      expect(b.state.allExpanded, isTrue);
    },
  );

  blocTest<HelpBloc, HelpState>(
    'an item opened before filtering stays open when it shows again',
    build: build,
    act: (b) => b
      ..add(const HelpItemToggled('dash'))
      ..add(const HelpQueryChanged('xyz'))
      ..add(const HelpQueryChanged('')),
    verify: (b) => expect(b.state.expanded, {'dash'}),
  );

  group('with the real strings', () {
    Future<List<String>> search(List<FaqItem> faq, String q) async {
      final bloc = HelpBloc(faq);
      addTearDown(bloc.close);
      bloc.add(HelpQueryChanged(q));
      await bloc.stream.first;
      return bloc.state.visible.map((i) => i.id).toList();
    }

    test('pt: "permissao" finds location and phone', () async {
      expect(await search(const HelpStringsPt().faq, 'permissao'), [
        'location',
        'phone',
      ]);
    });

    test('en: "permission" finds location and phone', () async {
      expect(await search(const HelpStringsEn().faq, 'permission'), [
        'location',
        'phone',
      ]);
    });

    test('es: "permiso" finds location and phone', () async {
      expect(await search(const HelpStringsEs().faq, 'permiso'), [
        'location',
        'phone',
      ]);
    });

    test('pt, en and es: "historico" finds only the history item', () async {
      for (final faq in [
        const HelpStringsPt().faq,
        const HelpStringsEn().faq,
        const HelpStringsEs().faq,
      ]) {
        expect(await search(faq, 'historico'), ['history']);
      }
    });

    test('keywords are not part of the shown copy', () {
      expect(const HelpStringsPt().faq[1].keywords, contains('permissão'));
    });
  });
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/text_fold.dart';
import 'faq_item.dart';

sealed class HelpEvent extends Equatable {
  const HelpEvent();

  @override
  List<Object?> get props => const [];
}

/// The search text changed.
final class HelpQueryChanged extends HelpEvent {
  const HelpQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// A question was tapped: open it, or close it if open.
final class HelpItemToggled extends HelpEvent {
  const HelpItemToggled(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// "Expand all" / "Collapse all", over the questions the search shows.
final class HelpExpandAllToggled extends HelpEvent {
  const HelpExpandAllToggled();
}

final class HelpState extends Equatable {
  const HelpState({
    required this.query,
    required this.expanded,
    required this.visible,
  });

  final String query;

  /// Ids of the open questions, also those the search hides.
  final Set<String> expanded;

  /// The questions the search keeps, in their original order.
  final List<FaqItem> visible;

  /// Every visible question is open (never true with nothing visible).
  bool get allExpanded =>
      visible.isNotEmpty && visible.every((i) => expanded.contains(i.id));

  @override
  List<Object?> get props => [query, expanded, visible];
}

/// Screen-local state of the help center: the search and which questions
/// are open. Filtering is synchronous, so there is nothing to debounce.
class HelpBloc extends Bloc<HelpEvent, HelpState> {
  HelpBloc(List<FaqItem> items)
    : _items = items,
      super(HelpState(query: '', expanded: const {}, visible: items)) {
    on<HelpQueryChanged>(
      (event, emit) => emit(
        HelpState(
          query: event.query,
          expanded: state.expanded,
          visible: _filter(event.query),
        ),
      ),
    );
    on<HelpItemToggled>((event, emit) {
      final expanded = {...state.expanded};
      if (!expanded.remove(event.id)) expanded.add(event.id);
      emit(
        HelpState(
          query: state.query,
          expanded: expanded,
          visible: state.visible,
        ),
      );
    });
    on<HelpExpandAllToggled>((event, emit) {
      final ids = state.visible.map((i) => i.id);
      final expanded = state.allExpanded
          ? ({...state.expanded}..removeAll(ids))
          : {...state.expanded, ...ids};
      emit(
        HelpState(
          query: state.query,
          expanded: expanded,
          visible: state.visible,
        ),
      );
    });
  }

  final List<FaqItem> _items;

  List<FaqItem> _filter(String query) {
    final needle = foldText(query.trim());
    if (needle.isEmpty) return _items;
    return [
      for (final item in _items)
        if (foldText(
          '${item.question} ${item.answer} ${item.keywords.join(' ')}',
        ).contains(needle))
          item,
    ];
  }
}

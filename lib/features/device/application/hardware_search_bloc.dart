import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class HardwareSearchEvent extends Equatable {
  const HardwareSearchEvent();

  @override
  List<Object?> get props => const [];
}

/// The search button was pressed: open the field, or close it and clear it.
final class HardwareSearchToggled extends HardwareSearchEvent {
  const HardwareSearchToggled();
}

/// The text of the field changed.
final class HardwareSearchChanged extends HardwareSearchEvent {
  const HardwareSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Whether the hardware list shows its search field and what it holds.
final class HardwareSearchState extends Equatable {
  const HardwareSearchState({this.open = false, this.query = ''});

  final bool open;
  final String query;

  /// Whether [name] stays in the list: always while the field is closed or
  /// empty, else when it holds the query (case and accents of the Latin
  /// alphabet aside).
  bool matches(String name) {
    final q = _fold(query.trim());
    return !open || q.isEmpty || _fold(name).contains(q);
  }

  static String _fold(String v) => v
      .toLowerCase()
      .replaceAll(RegExp('[áàâãä]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[íìîï]'), 'i')
      .replaceAll(RegExp('[óòôõö]'), 'o')
      .replaceAll(RegExp('[úùûü]'), 'u')
      .replaceAll('ç', 'c');

  @override
  List<Object?> get props => [open, query];
}

/// The search of the hardware list: a field that filters its tiles by name.
class HardwareSearchBloc
    extends Bloc<HardwareSearchEvent, HardwareSearchState> {
  HardwareSearchBloc() : super(const HardwareSearchState()) {
    on<HardwareSearchToggled>(
      (e, emit) => emit(HardwareSearchState(open: !state.open)),
    );
    on<HardwareSearchChanged>(
      (e, emit) => emit(HardwareSearchState(open: state.open, query: e.query)),
    );
  }
}

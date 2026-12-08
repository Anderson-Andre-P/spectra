import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class TabSelected extends Equatable {
  const TabSelected(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

/// The selected tab of a screen with tabs.
class TabBloc extends Bloc<TabSelected, int> {
  TabBloc() : super(0) {
    on<TabSelected>((e, emit) => emit(e.index));
  }
}

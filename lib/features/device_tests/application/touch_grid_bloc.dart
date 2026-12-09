import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class TouchGridEvent extends Equatable {
  const TouchGridEvent();

  @override
  List<Object?> get props => const [];
}

/// A finger at [local] inside the grid of size [area]. [pointer] tells
/// fingers apart; a finger that was already down (a drag) marks every cell
/// on the way from where it was, so a fast swipe skips none.
final class TouchGridPointer extends TouchGridEvent {
  const TouchGridPointer(this.local, this.area, {this.pointer = 0});

  final Offset local;
  final Size area;
  final int pointer;

  @override
  List<Object?> get props => [local, area, pointer];
}

/// The finger [pointer] left the screen: its next touch starts afresh.
final class TouchGridPointerUp extends TouchGridEvent {
  const TouchGridPointerUp({this.pointer = 0});

  final int pointer;

  @override
  List<Object?> get props => [pointer];
}

/// "Repetir": every cell untouched again.
final class TouchGridReset extends TouchGridEvent {
  const TouchGridReset();
}

final class TouchGridState extends Equatable {
  const TouchGridState({required this.total, this.touched = const {}});

  /// Cells in the grid.
  final int total;

  /// Indexes of the cells touched so far, row by row from the top left.
  final Set<int> touched;

  bool get complete => touched.length == total;

  @override
  List<Object?> get props => [total, touched];
}

/// The touchscreen test (frame 39): which cells of a [columns] × [rows]
/// grid a finger has crossed. It passes when every cell is [complete].
class TouchGridBloc extends Bloc<TouchGridEvent, TouchGridState> {
  TouchGridBloc({this.columns = 6, this.rows = 8})
    : assert(columns > 0 && rows > 0, 'the grid needs cells'),
      super(TouchGridState(total: columns * rows)) {
    on<TouchGridPointer>(_onPointer);
    on<TouchGridPointerUp>((event, _) => _last.remove(event.pointer));
    on<TouchGridReset>((_, emit) {
      _last.clear();
      emit(TouchGridState(total: state.total));
    });
  }

  final int columns;
  final int rows;

  /// Where each finger down was last seen, for a drag's next sample.
  final _last = <int, Offset>{};

  void _onPointer(TouchGridPointer event, Emitter<TouchGridState> emit) {
    final area = event.area;
    if (area.isEmpty) return;
    final cellWidth = area.width / columns;
    final cellHeight = area.height / rows;
    final from = _last[event.pointer] ?? event.local;
    _last[event.pointer] = event.local;

    // Samples along the segment at under half a cell, so no cell it
    // crosses is stepped over.
    final step = math.min(cellWidth, cellHeight) / 2;
    final distance = (event.local - from).distance;
    final samples = math.max(1, (distance / step).ceil());
    final touched = {...state.touched};
    for (var i = 0; i <= samples; i++) {
      final p = Offset.lerp(from, event.local, i / samples) ?? event.local;
      // A finger outside the grid counts for nothing.
      if (p.dx < 0 || p.dy < 0 || p.dx >= area.width || p.dy >= area.height) {
        continue;
      }
      final column = (p.dx / cellWidth).floor();
      final row = (p.dy / cellHeight).floor();
      touched.add(row * columns + column);
    }
    if (touched.length != state.touched.length) {
      emit(TouchGridState(total: state.total, touched: touched));
    }
  }
}

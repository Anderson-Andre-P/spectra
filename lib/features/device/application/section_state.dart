import 'package:equatable/equatable.dart';

import '../../../core/error/failure.dart';

enum SectionStatus { loading, ready, failure }

/// A reading of the device ([T]), with the recent history of its main number
/// for a chart (oldest first).
final class SectionState<T> extends Equatable {
  const SectionState({
    this.status = SectionStatus.loading,
    this.data,
    this.history = const [],
    this.lanes = const [],
    this.failure,
    this.reads = 0,
  });

  final SectionStatus status;
  final T? data;
  final List<double> history;

  /// The recent history of the extra numbers a screen plots next to the
  /// main one (a load per cluster, a clock), one list per sampler, oldest
  /// first; a slot with no reading is `null`.
  final List<List<double?>> lanes;
  final Failure? failure;

  /// Successful reads since the bloc started.
  final int reads;

  @override
  List<Object?> get props => [status, data, history, lanes, failure, reads];
}

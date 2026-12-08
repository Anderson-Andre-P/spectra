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
    this.failure,
  });

  final SectionStatus status;
  final T? data;
  final List<double> history;
  final Failure? failure;

  @override
  List<Object?> get props => [status, data, history, failure];
}

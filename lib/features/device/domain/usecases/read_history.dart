import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/reading_sample.dart';
import '../repositories/history_repository.dart';

/// Reads the samples stored since a time. Never throws.
final class ReadHistory implements UseCase<List<ReadingSample>, DateTime> {
  const ReadHistory(this._repository);

  final HistoryRepository _repository;

  @override
  Future<Result<List<ReadingSample>>> call(DateTime params) async {
    try {
      return Success(await _repository.since(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';

/// Reads one section of the device ([T]) through [_read], a repository
/// method. Any exception becomes a `Failure`; this never throws.
final class ReadSection<T> implements UseCase<T, NoParams> {
  const ReadSection(this._read);

  final Future<T> Function() _read;

  @override
  Future<Result<T>> call(NoParams params) async {
    try {
      return Success(await _read());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

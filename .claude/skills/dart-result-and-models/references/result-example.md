# Result, usecase, repository — a worked example

The real code lives in `lib/core/error/` (`result.dart`, `failure.dart`,
`app_exception.dart`, `failure_mapper.dart`) and `lib/core/usecase/usecase.dart`;
this page shows how a feature uses them.

## core (already in the template)

```dart
sealed class Result<S> extends Equatable { /* fold, map */ }
final class Success<S> extends Result<S> { const Success(this.value); final S value; }
final class ResultFailure<S> extends Result<S> { const ResultFailure(this.failure); final Failure failure; }

abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

// One mapping for the whole app. Takes Object: anything that is not a known
// AppException (a TypeError from a bad payload included) is unexpected.
Failure mapExceptionToFailure(Object error) => switch (error) {
  NetworkException() => const NetworkFailure(),
  UnauthorizedException() => const UnauthorizedFailure(),
  ServerException(:final statusCode) => ServerFailure(statusCode: statusCode),
  StorageException() => const StorageFailure(),
  _ => const UnexpectedFailure(),
};
```

## domain

```dart
abstract interface class ThingRepository {
  /// Throws an [AppException] subtype on failure.
  Future<Thing> get(String id);
}

final class GetThingParams extends Equatable {
  const GetThingParams(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class GetThing implements UseCase<Thing, GetThingParams> {
  const GetThing(this._repository);
  final ThingRepository _repository;

  @override
  Future<Result<Thing>> call(GetThingParams params) async {
    if (params.id.isEmpty) {
      return const ResultFailure(ValidationFailure('Informe o código'));
    }
    try {
      return Success(await _repository.get(params.id));
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e)); // the one place that maps
    }
  }
}
```

## data

```dart
class ThingRepositoryImpl implements ThingRepository {
  const ThingRepositoryImpl(this._api);
  final ApiClient _api; // throws NetworkException / ServerException / UnauthorizedException

  @override
  Future<Thing> get(String id) async =>
      ThingModel.fromJson(await _api.get('/things/$id'));
}
```

## application

```dart
on<ThingRequested>((event, emit) async {
  final result = await _getThing(GetThingParams(event.id));
  emit(result.fold(
    (thing) => state.copyWith(status: ViewStatus.ready, thing: thing),
    (failure) => state.copyWith(status: ViewStatus.failure, errorMessage: failure.message),
  ));
});
```

## Test shape

- Usecase: mock the repository; make it return a value and throw each `AppException` subtype (and a `TypeError`); assert the `Result` and the mapped `Failure`; `verify(...).called(1)`.
- Repository: fake or mock the datasource / `ApiClient`; assert the entity, and that transport errors surface as the right `AppException`.
- Model: fixture payload → entity, a payload with optional keys absent or `null`, and a malformed payload.

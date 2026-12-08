---
name: dart-result-and-models
description: Error handling and data modelling conventions for Dart/Flutter Clean Architecture — usecases return a sealed Result and never throw, repositories map typed exceptions to Failures, entities versus data models, hand-written fromJson/toJson (no json_serializable or generated files), and decimal quantities that must keep their precision. Use when writing a usecase, repository implementation, datasource, entity, model or JSON mapping, deciding how an error reaches the UI, parsing a server payload, or storing money, quantities or other decimal readings.
metadata:
  version: "1.1"
  scope: portable
---

# dart-result-and-models

## Errors: `Result<T>` in, exceptions below

- A **usecase never throws.** It implements `UseCase<T, Params>` and returns `Future<Result<T>>`. It is invoked like a function: `await someUseCase(params)`; one without input takes `NoParams`.
- `Result` is `sealed`: `Success(value)` or `ResultFailure(failure)`. Consume it with an exhaustive `switch` (no `default`) or `fold` / `map`.
- **Datasources and repositories throw typed exceptions**, all under one `AppException` base (`core/error/app_exception.dart`): `NetworkException` (no connection, timeout), `ServerException(statusCode:)` (non-2xx), `UnauthorizedException` (401), `StorageException`, or the base `AppException(message)` for anything else. A repository interface returns the plain value (`Future<User>`), not a `Result`.
- The **usecase catches** and maps through the one function `mapExceptionToFailure` (`core/error/failure_mapper.dart`): `try { return Success(await _repository.x()); } catch (e) { return ResultFailure(mapExceptionToFailure(e)); }`. The catch is deliberately broad — a `TypeError` from a bad payload must also come back as a `Failure`, never escape — and unknown errors map to `UnexpectedFailure`. Input checks return `ResultFailure(ValidationFailure(message))` before calling the repository. No usecase or repository invents its own mapping.
- The Bloc folds the `Result` into a state; widgets never see an exception.

Skeleton and a worked example: [references/result-example.md](references/result-example.md).

## Entities vs. models

| | `domain/entities/` | `data/models/` |
|---|---|---|
| What | Pure objects the business talks about; Flutter- and data-agnostic; `Equatable` | The wire/storage shape of an entity |
| Knows JSON | **No** | **Yes** — `fromJson` / `toJson` |
| Used by | usecases, Blocs, widgets | datasources and repository implementations only |

Only `data/` code constructs or references a model. A model extends or wraps its entity and converts at the repository boundary.

## JSON: hand-written, to the exact shape

`fromJson` / `toJson` are **written by hand**, matching the shape the reference client and the backend actually use — keys, nesting, envelope, casing, null handling. Never `@JsonSerializable`, `@JsonKey`, `json_annotation` or `*.g.dart` / `*.freezed.dart` files (`audit-golden-rules` flags them).

- Parse defensively: a malformed item must not break a whole list; a missing optional key is `null`, not a crash. Throw an `AppException` (it maps to `UnexpectedFailure`) only when the payload as a whole is unusable; add a dedicated subtype to `core/error` and to `mapExceptionToFailure` only if the UI must tell it apart.
- **Read a key that may be missing or null with an index and a nullable cast**: `json['nickname'] as String?` (missing → `null`), `switch (json['birth_date']) { final String s => DateTime.tryParse(s), _ => null }`. **Never use a map pattern for optional keys**: `{'city': final String? city}` does *not* match when `city` is absent — a nullable type in the pattern only accepts a present `null`, so the payload falls through to the error branch. Map patterns are for keys the contract guarantees.

  ```dart
  // address may be null or absent; inside it, city and state may be absent.
  static Address? _address(Object? json) => switch (json) {
    null => null,
    final Map<String, dynamic> map => Address(
      city: map['city'] as String?,
      state: map['state'] as String?,
    ),
    _ => throw const AppException('address is not an object'),
  };
  ```
- Keep the contract's source of truth explicit (the working reference client or the agreed API doc), and remove a modelled key that has no counterpart there.
- Test every model with a real payload fixture and a malformed one.

## Decimal quantities keep their precision

Money, totals, quantities and measured readings: **parse once, store without a lossy `double` round-trip, format only at display.** Store the user's decimal as the string they entered (or a decimal type), send it as such, and format with `NumberFormat` at the last moment. A `double` turns `10.10` into `10.1` and `0.1 + 0.2` into `0.30000000000000004`. `audit-golden-rules` flags `double` fields whose names match the configured words (`decimalFieldNames`).

If a derived value (a unit price) must be computed, do it in one place, right before use, and keep the inputs as decimals.

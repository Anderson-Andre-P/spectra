import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/domain/usecases/read_section.dart';

void main() {
  test('returns the value on success', () async {
    final result = await ReadSection<int>(() async => 7)(const NoParams());
    expect(result, const Success(7));
  });

  test('maps an unavailable reading to UnavailableFailure', () async {
    final result = await ReadSection<int>(
      () async => throw const UnavailableException('x'),
    )(const NoParams());
    expect(result, const ResultFailure<int>(UnavailableFailure()));
  });

  test('maps anything else to UnexpectedFailure and never throws', () async {
    final result = await ReadSection<int>(() async => throw StateError('boom'))(
      const NoParams(),
    );
    expect(result, const ResultFailure<int>(UnexpectedFailure()));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/failure_mapper.dart';

void main() {
  test('maps an unavailable reading to UnavailableFailure', () {
    expect(
      mapExceptionToFailure(const UnavailableException('no source')),
      const UnavailableFailure(),
    );
  });

  test('maps an unknown error to UnexpectedFailure', () {
    expect(mapExceptionToFailure(StateError('x')), const UnexpectedFailure());
  });
}

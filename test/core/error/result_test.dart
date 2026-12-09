import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result.fold', () {
    test('calls onSuccess for Success', () {
      const Result<int> result = Success(2);
      final out = result.fold((v) => 'ok $v', (f) => 'fail');
      expect(out, 'ok 2');
    });

    test('calls onFailure for ResultFailure', () {
      const Result<int> result = ResultFailure(UnavailableFailure());
      final out = result.fold((v) => 'ok', (f) => f.message);
      expect(out, const UnavailableFailure().message);
    });
  });

  group('Result.map', () {
    test('transforms the success value', () {
      const Result<int> result = Success(2);
      expect(result.map((v) => v * 10), const Success(20));
    });

    test('passes the same failure through', () {
      const failure = UnexpectedFailure();
      const Result<int> result = ResultFailure(failure);
      final mapped = result.map((v) => '$v');
      expect(mapped, const ResultFailure<String>(failure));
    });
  });

  test('equal successes compare equal', () {
    expect(const Success(1), const Success(1));
    expect(const Success(1), isNot(const Success(2)));
  });

  test('failures with the same message compare equal', () {
    expect(const UnexpectedFailure('a'), const UnexpectedFailure('a'));
    expect(const UnexpectedFailure('a'), isNot(const UnexpectedFailure('b')));
  });
}

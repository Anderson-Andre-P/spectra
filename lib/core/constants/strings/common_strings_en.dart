import 'common_strings.dart';

/// [CommonStrings] in American English.
class CommonStringsEn extends CommonStrings {
  const CommonStringsEn();

  @override
  String get back => 'Back';

  @override
  String errorCode(String code) => 'If it persists, report code $code.';

  @override
  String get unexpectedFailure => 'Something went wrong. Try again.';

  @override
  String get unavailableFailure =>
      'This reading is not available on this phone.';
}

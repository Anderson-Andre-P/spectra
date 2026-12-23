import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/app/navigation/device_test_pages.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';

void main() {
  test('every device test has a page, so none is listed and never opens', () {
    expect(deviceTestPages.keys.toSet(), DeviceTest.values.toSet());
  });
}

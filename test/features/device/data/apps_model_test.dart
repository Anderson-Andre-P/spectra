import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/apps_model.dart';

void main() {
  test('parses the apps and keeps the icon bytes', () {
    final apps = appsFromMap({
      'apps': [
        {
          'name': 'Chrome',
          'packageName': 'com.android.chrome',
          'versionName': '131.0',
          'targetSdk': 35,
          'sizeBytes': 312000000,
          'iconPng': Uint8List.fromList([1, 2, 3]),
        },
        {'name': 'No package'},
        {'packageName': 'no.name'},
      ],
    });
    expect(apps, hasLength(1));
    expect(apps.single.name, 'Chrome');
    expect(apps.single.targetSdk, 35);
    expect(apps.single.iconPng, [1, 2, 3]);
  });

  test('reads the system and Flutter flags, null when absent', () {
    final apps = appsFromMap({
      'apps': [
        {'name': 'A', 'packageName': 'a', 'isSystem': true, 'isFlutter': false},
        {'name': 'B', 'packageName': 'b'},
      ],
    });
    expect(apps[0].isSystem, isTrue);
    expect(apps[0].isFlutter, isFalse);
    expect(apps[1].isSystem, isNull);
    expect(apps[1].isFlutter, isNull);
  });

  test('no apps key gives an empty list', () {
    expect(appsFromMap({}), isEmpty);
  });
}

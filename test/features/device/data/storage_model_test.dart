import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/storage_model.dart';

void main() {
  test('parses storage and computes what is used', () {
    final s = storageFromMap({
      'totalBytes': 256,
      'freeBytes': 64,
      'fileSystem': 'f2fs',
      'encryption': 'FBE',
      'hasSdCard': false,
    });
    expect(s.usedBytes, 192);
    expect(s.usedRatio, .75);
    expect(s.fileSystem, 'f2fs');
    expect(s.hasSdCard, false);
  });

  test('without sizes there is no ratio', () {
    expect(storageFromMap({}).usedRatio, isNull);
  });
}

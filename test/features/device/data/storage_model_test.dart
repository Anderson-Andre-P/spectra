import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/storage_model.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';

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

  test('parses the sd card size', () {
    final s = storageFromMap({'sdTotalBytes': 100, 'sdFreeBytes': 25});
    expect(s.sdTotalBytes, 100);
    expect(s.sdFreeBytes, 25);
    expect(s.sdUsedBytes, 75);
    expect(s.sdUsedRatio, .75);
  });

  test('missing or mistyped sd keys read as null', () {
    final missing = storageFromMap({});
    expect(missing.sdTotalBytes, isNull);
    expect(missing.sdFreeBytes, isNull);
    final wrong = storageFromMap({'sdTotalBytes': 'big', 'sdFreeBytes': true});
    expect(wrong.sdTotalBytes, isNull);
    expect(wrong.sdFreeBytes, isNull);
    expect(wrong.sdUsedBytes, isNull);
    expect(wrong.sdUsedRatio, isNull);
  });

  test('sd ratio is null for a zero total and counts toward equality', () {
    expect(
      const StorageInfo(sdTotalBytes: 0, sdFreeBytes: 0).sdUsedRatio,
      isNull,
    );
    expect(const StorageInfo(sdFreeBytes: 5).sdUsedBytes, isNull);
    expect(
      const StorageInfo(sdTotalBytes: 1),
      isNot(const StorageInfo(sdTotalBytes: 2)),
    );
  });
}

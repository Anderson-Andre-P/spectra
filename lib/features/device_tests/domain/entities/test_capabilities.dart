import 'package:equatable/equatable.dart';

import 'device_test.dart';

/// Which tests this phone can run.
final class TestCapabilities extends Equatable {
  const TestCapabilities({this.unavailable = const {}, this.maxTouchPoints})
    : _flutterOnly = false;

  /// Only the tests Flutter runs by itself (no native side, e.g. iOS).
  const TestCapabilities.flutterOnly()
    : unavailable = const {},
      maxTouchPoints = null,
      _flutterOnly = true;

  final Set<DeviceTest> unavailable;

  /// Simultaneous touch points the screen reports; null when unknown.
  final int? maxTouchPoints;

  final bool _flutterOnly;

  bool isAvailable(DeviceTest t) {
    if (_flutterOnly && !t.flutterOnly) return false;
    if (unavailable.contains(t)) return false;
    if (t == DeviceTest.multitouch) {
      final points = maxTouchPoints;
      if (points != null && points < 2) return false;
    }
    return true;
  }

  List<DeviceTest> get available =>
      DeviceTest.values.where(isAvailable).toList();

  @override
  List<Object?> get props => [unavailable, maxTouchPoints, _flutterOnly];
}

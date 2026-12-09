import '../entities/test_capabilities.dart';

/// Which tests this phone can run.
abstract interface class TestCapabilitiesRepository {
  /// Never throws for a missing native side: that reads as
  /// [TestCapabilities.flutterOnly].
  Future<TestCapabilities> read();
}

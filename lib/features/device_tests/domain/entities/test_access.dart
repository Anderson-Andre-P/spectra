/// A runtime permission a test needs before it can read the hardware.
enum TestPermission {
  /// Wi-Fi scan results and GPS.
  location,

  /// Mobile signal per SIM.
  phone,

  /// The microphone test's recording.
  microphone,
}

/// Where a [TestPermission] stands.
enum TestAccess {
  granted,

  /// Not granted yet: asking again may show the system prompt.
  denied,

  /// Refused for good: only the app settings can grant it.
  blocked,
}

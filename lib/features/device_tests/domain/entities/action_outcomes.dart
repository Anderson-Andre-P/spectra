/// Which camera the system camera app is asked to open.
enum CameraFacing { rear, front }

/// How the system camera ended.
enum CameraOutcome {
  /// A picture was taken.
  ok,

  /// The person left without taking one.
  cancelled,

  /// No camera app could open (or the phone has no such camera).
  unavailable,
}

/// A haptic effect, from the lightest to the longest.
enum HapticEffect { tick, light, medium, strong, doubleTick }

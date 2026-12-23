import 'package:equatable/equatable.dart';

/// A permission the app can ask for.
enum AppPermission {
  location,
  phone,
  notification,
  microphone,

  /// Physical activity (the step counter, Android 10+).
  activity,
}

/// Where a permission stands.
enum PermissionState { granted, denied, permanentlyDenied }

/// A permission's state plus what the screen needs to pick its action.
final class PermissionStatus extends Equatable {
  const PermissionStatus({
    required this.state,
    this.serviceOn = true,
    this.declined = false,
  });

  final PermissionState state;

  /// Whether the system service behind it is on (location services); always
  /// `true` for the phone, notification and microphone permissions.
  final bool serviceOn;

  /// Whether the user chose "not now" in the app's own prompt.
  final bool declined;

  @override
  List<Object?> get props => [state, serviceOn, declined];
}

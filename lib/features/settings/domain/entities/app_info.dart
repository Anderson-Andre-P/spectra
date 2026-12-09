import 'package:equatable/equatable.dart';

/// The app's own version, as the platform reports it. A value the platform
/// cannot give is `null`.
final class AppInfo extends Equatable {
  const AppInfo({this.version, this.build});

  /// Human version, e.g. `1.0.0`.
  final String? version;

  /// Build number, e.g. `1`.
  final String? build;

  @override
  List<Object?> get props => [version, build];
}

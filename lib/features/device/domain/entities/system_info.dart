import 'package:equatable/equatable.dart';

/// The operating system and its state.
final class SystemInfo extends Equatable {
  const SystemInfo({
    this.androidVersion,
    this.apiLevel,
    this.securityPatch,
    this.kernel,
    this.buildId,
    this.bootloader,
    this.isRooted,
    this.selinux,
    this.verifiedBoot,
    this.encryption,
    this.playServicesVersion,
    this.webViewVersion,
    this.uptimeMs,
  });

  final String? androidVersion;
  final int? apiLevel;
  final String? securityPatch;
  final String? kernel;
  final String? buildId;

  /// `locked` or `unlocked`.
  final String? bootloader;
  final bool? isRooted;

  /// `enforcing` or `permissive`.
  final String? selinux;

  /// Verified boot state: `green`, `yellow`, `orange` or `red`.
  final String? verifiedBoot;

  /// Storage encryption: `file`, `block` or `none`.
  final String? encryption;
  final String? playServicesVersion;
  final String? webViewVersion;
  final int? uptimeMs;

  Duration? get uptime {
    final ms = uptimeMs;
    return ms == null ? null : Duration(milliseconds: ms);
  }

  @override
  List<Object?> get props => [
    androidVersion,
    apiLevel,
    securityPatch,
    kernel,
    buildId,
    bootloader,
    isRooted,
    selinux,
    verifiedBoot,
    encryption,
    playServicesVersion,
    webViewVersion,
    uptimeMs,
  ];
}

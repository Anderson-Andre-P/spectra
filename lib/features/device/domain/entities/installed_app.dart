import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// An app the user can launch.
final class InstalledApp extends Equatable {
  const InstalledApp({
    required this.name,
    required this.packageName,
    this.versionName,
    this.targetSdk,
    this.sizeBytes,
    this.isSystem,
    this.isFlutter,
    this.iconPng,
  });

  final String name;
  final String packageName;
  final String? versionName;
  final int? targetSdk;

  /// Size of the base APK.
  final int? sizeBytes;

  /// Shipped with the phone (`FLAG_SYSTEM`); `null` when unknown.
  final bool? isSystem;

  /// Carries the Flutter engine; `null` when it cannot be told.
  final bool? isFlutter;
  final Uint8List? iconPng;

  @override
  List<Object?> get props => [
    name,
    packageName,
    versionName,
    targetSdk,
    sizeBytes,
    isSystem,
    isFlutter,
    iconPng,
  ];
}

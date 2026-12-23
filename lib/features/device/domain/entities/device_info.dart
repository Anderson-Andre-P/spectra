import 'package:equatable/equatable.dart';

/// Who the phone is: model, maker and build identifiers.
final class DeviceInfo extends Equatable {
  const DeviceInfo({
    this.model,
    this.manufacturer,
    this.brand,
    this.codename,
    this.board,
    this.hardware,
    this.buildType,
    this.abis = const [],
    this.androidId,
    this.language,
    this.timeZone,
    this.product,
    this.fingerprint,
    this.socModel,
    this.ramBytes,
    this.screenWidthPx,
    this.screenHeightPx,
    this.densityDpi,
  });

  final String? model;
  final String? manufacturer;
  final String? brand;
  final String? codename;
  final String? board;
  final String? hardware;
  final String? buildType;
  final List<String> abis;
  final String? androidId;
  final String? language;
  final String? timeZone;
  final String? product;
  final String? fingerprint;

  /// The chip's marketing name (`Tensor G3`), Android 12+.
  final String? socModel;
  final int? ramBytes;
  final int? screenWidthPx;
  final int? screenHeightPx;
  final int? densityDpi;

  /// The manufacturer with the first letter in capitals ("Google").
  String? get manufacturerName {
    final m = manufacturer;
    return m == null || m.isEmpty ? null : m[0].toUpperCase() + m.substring(1);
  }

  @override
  List<Object?> get props => [
    model,
    manufacturer,
    brand,
    codename,
    board,
    hardware,
    buildType,
    abis,
    androidId,
    language,
    timeZone,
    product,
    fingerprint,
    socModel,
    ramBytes,
    screenWidthPx,
    screenHeightPx,
    densityDpi,
  ];
}

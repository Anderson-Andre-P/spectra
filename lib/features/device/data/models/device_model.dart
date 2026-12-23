import '../../domain/entities/device_info.dart';
import '../../domain/entities/system_info.dart';
import 'map_reader.dart';

/// Builds a [DeviceInfo] from the native `device` section.
DeviceInfo deviceFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return DeviceInfo(
    model: m.str('model'),
    manufacturer: m.str('manufacturer'),
    brand: m.str('brand'),
    codename: m.str('codename'),
    board: m.str('board'),
    hardware: m.str('hardware'),
    buildType: m.str('buildType'),
    abis: m.strings('abis'),
    androidId: m.str('androidId'),
    language: m.str('language'),
    timeZone: m.str('timeZone'),
    product: m.str('product'),
    fingerprint: m.str('fingerprint'),
    socModel: m.str('socModel'),
    ramBytes: m.integer('ramBytes'),
    screenWidthPx: m.integer('screenWidthPx'),
    screenHeightPx: m.integer('screenHeightPx'),
    densityDpi: m.integer('densityDpi'),
  );
}

/// Builds a [SystemInfo] from the native `system` section.
SystemInfo systemFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return SystemInfo(
    androidVersion: m.str('androidVersion'),
    apiLevel: m.integer('apiLevel'),
    securityPatch: m.str('securityPatch'),
    kernel: m.str('kernel'),
    buildId: m.str('buildId'),
    bootloader: m.str('bootloader'),
    isRooted: m.boolean('isRooted'),
    selinux: m.str('selinux'),
    verifiedBoot: m.str('verifiedBoot'),
    encryption: m.str('encryption'),
    playServicesVersion: m.str('playServicesVersion'),
    webViewVersion: m.str('webViewVersion'),
    uptimeMs: m.integer('uptimeMs'),
  );
}

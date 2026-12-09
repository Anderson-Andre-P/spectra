# Native device channel contract

The Dart app reads real hardware and system data from Android through one
`MethodChannel` and one `EventChannel`. Dart never parses strings from the
platform: native sends **raw numbers, booleans and short strings**; Dart
formats units (GB, MHz, °C) and copy.

- `MethodChannel('app.spectra/device')`, method `read`, argument
  `{'section': <name>}`, returns `Map<String, Object?>`.
- `EventChannel('app.spectra/sensors')` streams a merged `Map` about every
  500 ms while there is a listener (see *sensors*).
- Method `openLocationSettings`, no arguments, returns `bool`: starts
  `Settings.ACTION_LOCATION_SOURCE_SETTINGS` in a new task (`true`), or
  `false` when it cannot start. Dart treats a missing channel as a no-op.
- Rules: a value the device cannot give is `null` (key present or absent,
  both mean "unavailable") — never a made-up number. Sizes are **bytes**,
  frequencies **kHz**, temperatures **°C** (double), voltage **mV**, current
  **µA** (signed: negative = discharging), time **ms**.
- Never throw to Dart for a missing value; catch and return `null`. An
  unknown section is a `PlatformException(code: 'unknown_section')`.
- Reads must be cheap (< 50 ms) except `apps`, `camera` and `gpu`, which Dart
  calls once and caches. Run them off the main thread where the API allows.
- No runtime permission prompts. Permissions go in the manifest; a value that
  needs a permission the user has not granted is `null`.

## Sections

### `cpu`
`chipset` (SoC model: `Build.SOC_MODEL` / `SOC_MANUFACTURER` on 31+, else
`Build.HARDWARE`), `abis` (list), `is64Bit` (bool), `governor`,
`cores`: list of `{index, online (bool), minKhz, maxKhz, curKhz, governor,
part}` read from `/sys/devices/system/cpu/cpuN/cpufreq/*` and `part` as the
`CPU part` hex from `/proc/cpuinfo` (Dart maps it to a name such as
Cortex-X3). `coreCount`. `usagePercent`: from `/proc/stat` deltas when
readable, else `null`.

### `gpu`
Created once with an offscreen EGL pbuffer: `renderer`, `vendor`,
`glEsVersion` (e.g. `3.2`), `glExtensionCount`, `vulkanVersion` (from
`PackageManager` feature `FEATURE_VULKAN_HARDWARE_VERSION`, formatted by Dart
from the int `vulkanVersionInt`), `usagePercent` and `frequencyMhz` /
`maxFrequencyMhz` from `/sys/class/kgsl/kgsl-3d0/*` or
`/sys/class/devfreq/*` when readable, else `null`.

### `memory`
From `ActivityManager.MemoryInfo` and `/proc/meminfo`: `totalBytes`,
`availableBytes`, `cachedBytes`, `swapTotalBytes`, `swapFreeBytes`,
`perAppLimitMb` (`getMemoryClass`), `largeHeapMb` (`getLargeMemoryClass`),
`type` and `speedMhz` (null unless a reliable source exists).

### `storage`
`StatFs` on the data dir: `totalBytes`, `freeBytes`. `fileSystem` (from
`/proc/mounts` for `/data`: f2fs, ext4…), `encryption` (`FBE`, `FDE`, null;
from `ro.crypto.type` / `StorageManager.isEncrypted`), `hasSdCard` (bool),
`type` (UFS/eMMC, best effort from sysfs, else null).

### `battery`
`levelPercent`, `status` (`charging|discharging|full|not_charging|unknown`),
`plugged` (`ac|usb|wireless|none`), `health` (`good|overheat|dead|
over_voltage|failure|cold|unknown`), `voltageMv`, `currentUa`
(`BATTERY_PROPERTY_CURRENT_NOW`), `temperatureC`, `technology`,
`chargeCounterUah`, `designCapacityMah` (`PowerProfile` `battery.capacity` by
reflection), `cycleCount` (`EXTRA_CYCLE_COUNT`, API 34+),
`chargeFullUah` when exposed.

### `display`
`widthPx`, `heightPx`, `densityDpi`, `xdpi`, `ydpi`, `refreshRateHz`,
`supportedRefreshRatesHz` (list), `hdrTypes` (list of `hdr10|hdr10_plus|
dolby_vision|hlg`), `isWideColorGamut` (bool), `brightnessPercent`
(`Settings.System.SCREEN_BRIGHTNESS`), `screenTimeoutMs`.

### `camera`
`cameras`: list of `{id, facing (back|front|external), megapixels (from
SENSOR_INFO_PIXEL_ARRAY_SIZE), aperture, focalLengthMm, hasOis (bool),
hasFlash (bool), maxVideo (e.g. `4K at 60 fps`, from the stream
configuration map), hasRaw (bool), hardwareLevel (legacy|limited|full|
level_3|external)}`; logical multi-camera ids included once, physical ones
listed too.

### `thermal`
`status` (`PowerManager.currentThermalStatus` as `none|light|moderate|
severe|critical|emergency|shutdown`, null below API 29), `isThrottling`
(status ≥ moderate), `batteryTemperatureC`, `zones`: list of `{name,
temperatureC}` from `/sys/class/thermal/thermal_zone*/{type,temp}` when
readable (empty list otherwise), `zoneCount`.

### `sensors`
`total` (count of `Sensor`s), `available`: list of type keys among
`accelerometer, gyroscope, magnetometer, light, proximity, barometer,
ambientTemperature, gravity, stepCounter`. Live values come from the
EventChannel as `{accelerometer: [x,y,z], gyroscope: [x,y,z], magnetometer:
[x,y,z], gravity: [x,y,z], light: [lux], proximity: [cm], barometer: [hPa],
ambientTemperature: [°C], stepCounter: [steps]}` — only keys with a sensor and
at least one event. Register listeners on `onListen`, unregister on
`onCancel`.

### `device`
`model`, `manufacturer`, `brand`, `codename` (`Build.DEVICE`), `board`,
`hardware`, `buildType`, `abis`, `androidId` (`Settings.Secure.ANDROID_ID`),
`language` (`en-US` tag), `timeZone` (id), `product`.

### `system`
`androidVersion` (release), `apiLevel`, `securityPatch`, `kernel`
(`os.version`), `buildId`, `bootloader` (`locked|unlocked|null`, from
`ro.boot.verifiedbootstate`/`ro.boot.flash.locked`), `isRooted` (bool, simple
`su` binaries / test-keys check), `selinux` (`enforcing|permissive|null`),
`playServicesVersion` (PackageInfo of `com.google.android.gms`),
`webViewVersion` (`WebView.getCurrentWebViewPackage`), `uptimeMs`
(`SystemClock.elapsedRealtime`).

### `network`
Wi-Fi (null fields when not connected or not permitted): `wifi` =
`{ssid, rssiDbm, linkSpeedMbps, frequencyMhz, channel, standard
(`wifi4|wifi5|wifi6|wifi6e|wifi7|legacy`), localIp, dns}`. Cellular:
`cellular` = `{carrier, technology (`2g|3g|4g|5g|null`), signalDbm}`.
`isOnline` (bool).

### `wireless`
`bluetooth` `{supported, enabled, le, version}` (`version` from
`bluetooth_le` + `BluetoothAdapter` features, best effort), `nfc`
`{supported, enabled}`, `uwb` (bool), `wifiDirect` (bool), `infrared`
(bool), `usb` `{host, accessory}`, `simSlots` (`TelephonyManager.
activeModemCount`), `hasEsim` (`EuiccManager.isEnabled`), `gnss`: list of
constellation names when known (else `["GPS"]` if the GPS feature exists),
`visibleSatellites` / `usedSatellites` (null — needs a location callback;
leave null).

### `apps`
User-launchable apps via a launcher-intent `<queries>` entry (no
`QUERY_ALL_PACKAGES`): list of `{name, packageName, versionName,
targetSdk, sizeBytes (base APK file length), iconPng (Uint8List, 96×96)}`,
sorted by name.

### `tests`
Capability checks, not interactive tests: `display` (bool), `multitouchPoints`
(int, from `FEATURE_TOUCHSCREEN_MULTITOUCH_*`), `flashlight`, `loudspeaker`
(`FEATURE_AUDIO_OUTPUT`), `microphone`, `proximity`, `lightSensor`,
`vibration` (`Vibrator.hasVibrator`), `fingerprint`
(`FEATURE_FINGERPRINT`/`BiometricManager`), `volumeButtons` (always null: not
detectable).

### `app`
This app's own version from `PackageManager.getPackageInfo(packageName, 0)`:
`versionName` (string) and `versionCode` (int; `longVersionCode` on API 28+,
else `versionCode`). Either is `null` when the lookup fails.

## Android manifest

Normal permissions: `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`,
`BLUETOOTH` (maxSdk 30), `NFC`, plus `<queries>` for the launcher intent.
Runtime permissions, asked in context on the Network tab and never at launch:
`ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` (Wi-Fi name) and
`READ_PHONE_STATE` (network type). Until granted, those fields stay null.

## iOS

Not implemented: the channel is absent and Dart shows an "unavailable on
this system" state.

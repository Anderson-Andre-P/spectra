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
- No runtime permission prompts from native code: Dart asks (see
  "Permissions" below). Permissions go in the manifest; a value that needs a
  permission the user has not granted is `null`, and native code checks
  `checkSelfPermission` instead of relying on a `SecurityException`.

## Sections

### `cpu`
`chipset` (SoC model: `Build.SOC_MODEL` / `SOC_MANUFACTURER` on 31+, else
`Build.HARDWARE`), `abis` (list), `is64Bit` (bool), `governor`,
`cores`: list of `{index, online (bool), minKhz, maxKhz, curKhz, governor,
part}` read from `/sys/devices/system/cpu/cpuN/cpufreq/*` and `part` as the
`CPU part` hex from `/proc/cpuinfo` (Dart maps it to a name such as
Cortex-X3). Dart drops the three clocks of a core whose `maxKhz` is below
100 000 (emulators report 1–2 kHz), so no "0 MHz" or made-up load shows.
`coreCount`. `usagePercent` (0–100) and `usageSource`, which says where it
came from:
- `"stat"` — CPU use from `/proc/stat` deltas since the previous read (old
  Android; Android 8+ denies the file to apps). The first read only primes
  the delta and gives `null`.
- `"frequency"` — a load *estimate* (Dart titles it "Carga da CPU"): the mean
  over online cores of `(scaling_cur_freq − cpuinfo_min_freq) /
  (cpuinfo_max_freq − cpuinfo_min_freq) × 100`. Core list and min/max are
  read once; a core whose `cpuinfo_max_freq` is below 100 000 kHz (emulators
  report 1–2 kHz) or not above its min is left out.
- `"process"` — only this app's own use (Dart labels it "CPU do app" and
  captions "só este app, não o aparelho todo"): `Process.getElapsedCpuTime`
  delta / (wall time × available cores) × 100 since the previous read; the
  first read only primes it. Used when neither source above works (emulators:
  `/proc/stat`, `/proc/loadavg` and `/proc/pressure/cpu` are denied to apps by
  SELinux, `cpufreq` limits are bogus). Never the system's load.
- `null` (with `usagePercent` `null`) — none is available: the UI shows
  "unavailable".

### `gpu`
Created once with an offscreen EGL pbuffer: `renderer`, `vendor`,
`glEsVersion` (e.g. `3.2`), `glExtensionCount`, `vulkanVersion` (from
`PackageManager` feature `FEATURE_VULKAN_HARDWARE_VERSION`, formatted by Dart
from the int `vulkanVersionInt`), `usagePercent` and `frequencyMhz` /
`maxFrequencyMhz` from `/sys/class/kgsl/kgsl-3d0/*` or
`/sys/class/devfreq/*` when readable, else `null`.
`usagePercent` reads only kgsl (`gpu_busy_percentage`, else
`devfreq/gpu_load`, Qualcomm Adreno); `null` means "unavailable on this
device" (no kgsl, e.g. Mali, PowerVR or the emulator), never `0`.

### `memory`
From `ActivityManager.MemoryInfo` and `/proc/meminfo`: `totalBytes`,
`availableBytes`, `cachedBytes`, `swapTotalBytes`, `swapFreeBytes`,
`perAppLimitMb` (`getMemoryClass`), `largeHeapMb` (`getLargeMemoryClass`),
`type` and `speedMhz` (null unless a reliable source exists).

### `storage`
`StatFs` on the data dir: `totalBytes`, `freeBytes`. `fileSystem` (from
`/proc/mounts` for `/data`: f2fs, ext4…), `encryption` (`FBE`, `FDE`, null;
from `ro.crypto.type` / `StorageManager.isEncrypted`), `hasSdCard` (bool, true when a removable volume is mounted),
`sdTotalBytes` / `sdFreeBytes` (`StatFs` on that volume: `StorageVolume.directory`
on API 30+, the removable `getExternalFilesDirs` entry on 24-29; null when no
card is mounted or it cannot be read),
`type` (UFS/eMMC, best effort from sysfs, else null).

### `battery`
`levelPercent`, `status` (`charging|discharging|full|not_charging|unknown`),
`plugged` (`ac|usb|wireless|none`), `health` (`good|overheat|dead|
over_voltage|failure|cold|unknown`), `voltageMv`, `currentUa`
(`BATTERY_PROPERTY_CURRENT_NOW`), `temperatureC`, `technology`,
`chargeCounterUah`, `designCapacityMah` (`PowerProfile` `battery.capacity` by
reflection), `cycleCount` (`EXTRA_CYCLE_COUNT`, API 34+),
`chargeFullUah` (`/sys/class/power_supply/battery/charge_full` when an app may
read it, else `chargeCounterUah * scale / level` once the level is 20% or more,
null below), `chargeTimeRemainingMs`
(`BatteryManager.computeChargeTimeRemaining`, API 28+, null unless charging and
the platform has an estimate).

### `display`
`widthPx`, `heightPx`, `densityDpi`, `xdpi`, `ydpi`, `refreshRateHz`,
`supportedRefreshRatesHz` (list), `hdrTypes` (list of `hdr10|hdr10_plus|
dolby_vision|hlg`), `isWideColorGamut` (bool), `brightnessPercent`
(`Settings.System.SCREEN_BRIGHTNESS`), `adaptiveBrightness` (bool,
`SCREEN_BRIGHTNESS_MODE` is automatic), `peakLuminanceNits` (double,
`Display.HdrCapabilities.getDesiredMaxLuminance`, null unless the phone states
it), `screenTimeoutMs`. The percentage of each colour gamut (sRGB, DCI-P3,
Rec. 2020) and the panel technology are not exposed by any public API, so they
are not part of the contract.

### `camera`
`cameras`: list of `{id, facing (back|front|external), megapixels (from
SENSOR_INFO_PIXEL_ARRAY_SIZE), aperture, focalLengthMm, hasOis (bool),
hasFlash (bool), maxVideo (e.g. `4K at 60 fps`, from the stream
configuration map), hasRaw (bool), hardwareLevel (legacy|limited|full|
level_3|external), focalLength35Mm (focal length x 43.27 / sensor diagonal from
`SENSOR_INFO_PHYSICAL_SIZE`), fieldOfViewDeg (diagonal, same inputs),
hasAutofocus (any `CONTROL_AF_AVAILABLE_MODES` other than off), hasManualSensor,
hasBurst (`REQUEST_AVAILABLE_CAPABILITIES`), hasHdr (`DYNAMIC_RANGE_TEN_BIT`,
API 33+, else null)}`; logical multi-camera ids included once, physical ones
listed too.

### `thermal`
`status` (`PowerManager.currentThermalStatus` as `none|light|moderate|
severe|critical|emergency|shutdown`, null below API 29), `isThrottling`
(status ≥ moderate), `batteryTemperatureC`, `zones`: list of `{name,
temperatureC}` from `/sys/class/thermal/thermal_zone*/{type,temp}` when
readable (empty list otherwise), `zoneCount`, `headroom` (double,
`PowerManager.getThermalHeadroom(0)`, API 30+: 0 cold to 1 at the severe
throttling limit, null when the platform has no estimate). The temperature at
which a zone throttles is not exposed by any public API, so no limit in °C is
part of the contract.

### `sensors`
`total` (count of `Sensor`s), `available`: list of type keys among
`accelerometer, gyroscope, magnetometer, light, proximity, barometer,
ambientTemperature, gravity, stepCounter`. `names` (map from those keys to `Sensor.getName()` of the default sensor), `proximityMaxCm` (double,
`Sensor.maximumRange` of the default proximity sensor; null without one). Live values come from the
EventChannel as `{accelerometer: [x,y,z], gyroscope: [x,y,z], magnetometer:
[x,y,z], gravity: [x,y,z], light: [lux], proximity: [cm], barometer: [hPa],
ambientTemperature: [°C], stepCounter: [steps]}` — only keys with a sensor and
at least one event. Register listeners on `onListen`, unregister on
`onCancel`.

### `device`
`model`, `manufacturer`, `brand`, `codename` (`Build.DEVICE`), `board`,
`hardware`, `buildType`, `abis`, `androidId` (`Settings.Secure.ANDROID_ID`),
`language` (`en-US` tag), `timeZone` (id), `product`, `fingerprint`
(`Build.FINGERPRINT`), `socModel` (`Build.SOC_MODEL`, API 31+), `ramBytes`
(`ActivityManager.MemoryInfo.totalMem`), `screenWidthPx`, `screenHeightPx`,
`densityDpi` (`DisplayMetrics`). The serial and IMEI are not readable by an
app (privileged permissions), so they are not part of the contract.

### `system`
`androidVersion` (release), `apiLevel`, `securityPatch`, `kernel`
(`os.version`), `buildId`, `bootloader` (`locked|unlocked|null`, from
`ro.boot.verifiedbootstate`/`ro.boot.flash.locked`), `isRooted` (bool, simple
`su` binaries / test-keys check), `selinux` (`enforcing|permissive|null`), `verifiedBoot`
(`green|yellow|orange|red|null`, `ro.boot.verifiedbootstate`), `encryption`
(`file|block|none|null`, `ro.crypto.type`, else
`DevicePolicyManager.storageEncryptionStatus`),
`playServicesVersion` (PackageInfo of `com.google.android.gms`),
`webViewVersion` (`WebView.getCurrentWebViewPackage`), `uptimeMs`
(`SystemClock.elapsedRealtime`).

### `network`
Wi-Fi (null fields when not connected or not permitted): `wifi` =
`{ssid, rssiDbm, linkSpeedMbps, frequencyMhz, channel, standard
(`wifi4|wifi5|wifi6|wifi6e|wifi7|legacy`), localIp, ipv6 (first global or
link-local, no zone), gateway (IPv4 default route), dns}`. Cellular:
`cellular` = `{carrier, technology (`2g|3g|4g|5g|null`), signalDbm}`.
`isOnline` (bool).

### `wireless`
`bluetooth` `{supported, enabled, le, leAudio, version}` (`leAudio`:
`BluetoothAdapter.isLeAudioSupported`, API 33+; `version` from
`bluetooth_le` + `BluetoothAdapter` features, best effort), `nfc`
`{supported, enabled, hce}` (`FEATURE_NFC_HOST_CARD_EMULATION`), `wifi`
`{supported, enabled, maxStandard}` (`FEATURE_WIFI`,
`WifiManager.isWifiEnabled`, newest `isWifiStandardSupported` generation,
API 30+), `locationEnabled` (`LocationManager.isLocationEnabled`,
API 28+), `uwb` (bool), `wifiDirect` (bool), `infrared`
(bool), `usb` `{host, accessory}`, `simSlots` (`TelephonyManager.
activeModemCount`), `hasEsim` (`EuiccManager.isEnabled`), `gnss`: list of
constellation names when known (else `["GPS"]` if the GPS feature exists),
`visibleSatellites` / `usedSatellites` (null — needs a location callback;
leave null).

### `apps`
User-launchable apps via a launcher-intent `<queries>` entry (no
`QUERY_ALL_PACKAGES`): list of `{name, packageName, versionName,
targetSdk, sizeBytes (base APK file length), isSystem (`FLAG_SYSTEM`),
isFlutter (`libflutter.so` in the lib folder or in any APK of the app),
iconPng (Uint8List, 96×96)}`,
sorted by name.

### `tests`
Capability checks, not interactive tests (the interactive ones are in
*Hardware tests* below): `display` (bool), `multitouchPoints`
(int, from `FEATURE_TOUCHSCREEN_MULTITOUCH_*`), `flashlight`, `loudspeaker`
(`FEATURE_AUDIO_OUTPUT`), `microphone`, `proximity`, `lightSensor`,
`vibration` (`Vibrator.hasVibrator`), `fingerprint`
(API ≥ 29: `BiometricManager.canAuthenticate()` is not `NO_HARDWARE`/
`HW_UNAVAILABLE`; API 28: `FEATURE_FINGERPRINT`; below 28: `false`),
`volumeButtons` (always null: not detectable), `earpiece`
(`AudioManager.getDevices(GET_DEVICES_OUTPUTS)` lists a
`TYPE_BUILTIN_EARPIECE`), `accelerometer`, `bluetooth` (`FEATURE_BLUETOOTH`),
`battery` (`EXTRA_PRESENT` of the sticky `ACTION_BATTERY_CHANGED`), `compass`
(magnetometer and accelerometer both present), `gyroscope`, `wifi`
(`FEATURE_WIFI`), `gps` (`FEATURE_LOCATION_GPS`), `sim` (`FEATURE_TELEPHONY`),
`powerButton` (always null), `rearCamera` (`FEATURE_CAMERA`), `frontCamera`
(`FEATURE_CAMERA_FRONT`), `haptics` (`Vibrator.hasAmplitudeControl`); the
screen rotation test follows `accelerometer`. A key that is `null` means
"unknown".

### `app`
This app's own version from `PackageManager.getPackageInfo(packageName, 0)`:
`versionName` (string) and `versionCode` (int; `longVersionCode` on API 28+,
else `versionCode`). Either is `null` when the lookup fails.

## History (background readings)

A foreground service (`device/HistoryService.kt`) samples the overview
readings every **10 s** while the "background history" flag is on, and
`device/HistoryStore.kt` keeps them in an app-private file
(`files/history.csv`, one point per line). Each point is appended; the file
is rewritten to the last **70 min** every 30 appends (5 min) and right away
when the clock went back (stored points more than 60 s after the new one
are dropped). `history` ignores points older than 70 min in between. The service samples at the same rate whether the app is
open or not; the 2-s live resolution comes from Dart. It is never started
at boot: only `startHistory` starts it.

- Method `history`, argument `{'since': <epoch ms>}`, returns
  `List<Map<String, Object?>>`, oldest first, the points with
  `at >= since`. Each point:
  `{at: int (epoch ms), cpu, gpu, ram, battery, cpuTemp, batteryTemp: double?}`
  — `cpu`/`gpu` use % (`cpu` from the same source as the `cpu` section's
  `usageSource`; the point does not carry it), `ram` % in use (`(total − available) / total × 100`),
  `battery` level %, `cpuTemp` a `cpu`/`soc`/`tsens` zone else the hottest
  zone (same rule as `ThermalInfo.cpuTemperatureC`), `batteryTemp` °C. A
  reading the phone does not give is `null` (a gap, never `0`). No file or a
  read error → empty list.
- Method `startHistory`, no arguments, returns `bool`: starts the service
  (`startForegroundService` on API 26+) only when the flag is on; `false`
  when the flag is off or the system refuses.
- Method `stopHistory`, no arguments, returns `bool`: when a start was
  requested, sends the service a halt command with `startService` (handled
  after any pending start, so it never stops a service before its
  `startForeground`); `false` when there was nothing to stop.
- Method `historyEnabled`, no arguments, returns `bool`: the flag
  (`SharedPreferences` `spectra_history`, key `enabled`, default `true`).
- Method `setHistoryEnabled`, argument `{'on': bool}`, returns `bool`
  (`false` when `on` is missing): stores the flag; `false` also stops the
  service. `true` does not start it — Dart calls `startHistory`.
- Notification: channel `history` ("Histórico", low importance, silent),
  ongoing, title "Histórico em segundo plano", text "Spectra está
  registrando o histórico do aparelho", tap opens the app, action "Parar"
  sets the flag to `false` and stops the service. Copy in
  `res/values{,-pt-rBR,-es}/strings.xml`. If `POST_NOTIFICATIONS` (API 33+,
  asked by Dart) is denied, the service still runs and the system hides
  the notification.
- The flag and start/stop calls run on the channel's single worker thread
  (in call order) and answer on the main thread.
- None of these methods throws to Dart; Dart treats a missing channel as
  empty list / no-op / `false`.

## Hardware tests

Interactive tests use their own channels; the Dart side is
`core/platform/hardware_test_channel.dart`. A missing channel or a
`PlatformException` is `UnavailableException` in Dart.

- `MethodChannel('app.spectra/tests')`:
  - `setTorch {on: bool}`: torch on/off, no camera permission.
  - `playTone {output: 'speaker'|'earpiece'}`: a 1 kHz sine, looped until
    `stopTone` (media volume for `speaker`, communication mode for
    `earpiece`). `stopTone`: stops it.
  - `vibrate`: pattern 150 on, 100 off, 600 on, 100 off, 150 on (ms).
  - `openBluetoothSettings`: starts the system Bluetooth settings.
  - `playRecording`: plays the last recording; the call returns when playback
    ends. `discardRecording`: drops it from memory and also stops any
    playback in progress; a pending `playRecording` then completes with
    `false` (not played to the end). Dart ignores the value, so leaving
    mid-playback is defined.
  - `authenticate {title, subtitle, cancel}`: `BiometricPrompt` (API 28+),
    returns `'success'|'failed'|'canceled'|'noneEnrolled'|'unavailable'|
    'lockout'`. Below API 28, or without `FEATURE_FINGERPRINT`:
    `unavailable`. No enrolled fingerprint (`FingerprintManager`, so an
    enrolled face does not count) → `noneEnrolled`; on API 30+ the prompt
    allows only `BIOMETRIC_STRONG`. A failed match does not answer (the
    person may retry). User cancel, the `cancel` button or a cancelled
    prompt → `canceled`; lockout (also permanent) → `lockout`; any other
    error → `failed`. A second call cancels the first one (`canceled`).
- `EventChannel('app.spectra/recording')`: listening starts a 3 s recording
  kept only in memory. Events `{level: double 0..1, elapsedMs: int}` every
  100 ms; the stream ends after 3 s. Cancelling stops and discards it (a
  recording that already ended stays until `discardRecording` or the next
  listen). `RECORD_AUDIO` must already be granted (Dart asks); without it
  the stream errors with `permission`. A microphone that cannot record
  errors with `unavailable`; a recording stopped by the Activity pausing or
  by `discardRecording` errors with `interrupted`. `playRecording` without
  a recording errors with `unavailable`.
- `EventChannel('app.spectra/keys')`: while listened,
  `MainActivity.dispatchKeyEvent` consumes the `ACTION_DOWN` and `ACTION_UP`
  of the volume keys before Flutter sees them (the volume does not change)
  and emits `'up'` or `'down'` on each down (key repeats are consumed but
  not sent). Cancelling releases them. Releasing on pause
  leaves the stream open but silent; Dart listens again to capture again.
- `EventChannel('app.spectra/headphones')`: `true` while an output of type
  `TYPE_WIRED_HEADSET`, `TYPE_WIRED_HEADPHONES`, `TYPE_USB_HEADSET`,
  `TYPE_BLUETOOTH_A2DP`, `TYPE_BLUETOOTH_SCO`, `TYPE_BLE_HEADSET`,
  `TYPE_BLE_SPEAKER` or `TYPE_HEARING_AID` is connected (`AudioManager.getDevices(
  GET_DEVICES_OUTPUTS)`), else `false`. Listening emits the current value,
  then each change (an `AudioDeviceCallback` on the main looper; an equal
  value is not sent again). Cancelling and engine detach unregister the
  callback; an Activity pause does not (nothing is held). Dart shares one
  native listener among all subscriptions (a late one gets the last value
  first; `cancel` is sent when the last one leaves). No native side (iOS)
  emits a single `false` and closes; a native error is
  `UnavailableException`.
- Gating: a missing native side never errors on an EventChannel, so callers
  gate the streams on the `tests` capabilities (`headphones` reads as
  `false` instead).
- Lifecycle: native releases the torch and volume-key capture and stops the
  tone, vibration, recording and playback when the Activity pauses or is
  destroyed and when the engine detaches. A showing fingerprint prompt is
  closed (answering `canceled`) when the Activity stops or is destroyed and
  when the engine detaches, not on pause: on some phones the prompt itself
  pauses the Activity. Dart also calls the stop methods
  (`setTorch false`, `stopTone`, `discardRecording`, stream cancel) when a
  test is left.

### Radio, motion and action tests

Dart side: `core/platform/signal_test_channel.dart`. A `PlatformException`
or a missing method channel is `UnavailableException`; an EventChannel error
event is too (a missing native side never errors on an EventChannel, so
callers gate the streams on the `tests` capabilities). The permissions are
asked by Dart (`permission_handler`) after the app's own dialog; native only
reads, and answers `permission` when one is missing.

- `MethodChannel('app.spectra/signals')`:
  - `wifiScan`: `WifiManager.startScan` and waits (at most 8 s) for
    `SCAN_RESULTS_AVAILABLE_ACTION`; a scan the system refuses (throttled)
    answers with the cached results. Returns a list, strongest first, of
    `{ssid: String? (null if hidden), rssi: int dBm, frequencyMhz: int,
    secured: bool? (capabilities contain WPA, WEP, SAE, EAP or OWE),
    connected: bool (BSSID equals the current connection's)}`. Needs
    `ACCESS_FINE_LOCATION` (granted) and `CHANGE_WIFI_STATE`. Errors:
    `unavailable` (Wi-Fi off, no manager, scan replaced by another),
    `permission`.
  - `captureImage {facing: 'front'|'rear'}`: starts
    `MediaStore.ACTION_IMAGE_CAPTURE` for result, with the facing hints
    `android.intent.extras.CAMERA_FACING`, `...LENS_FACING_FRONT` and
    `android.intent.extra.USE_FRONT_CAMERA`. No `EXTRA_OUTPUT`: nothing is
    stored and no `CAMERA` permission is needed (the manifest `<queries>`
    lists `android.media.action.IMAGE_CAPTURE`). Answers when the camera
    app closes (`MainActivity.onActivityResult`): `'ok'` (`RESULT_OK`),
    `'cancelled'` (any other result, or a second call / Activity destroy
    while waiting), `'unavailable'` (no camera of that facing in
    `CameraManager`, or no app resolves the intent). Camera apps may ignore
    the facing hint; the person switches in the app.
- `MethodChannel('app.spectra/tests')`, method `haptic {effect}` with
  `tick|light|medium|strong|double`: API 29+ uses
  `VibrationEffect.createPredefined` (`EFFECT_TICK`, `EFFECT_CLICK`,
  `EFFECT_HEAVY_CLICK`, `EFFECT_DOUBLE_CLICK` for tick, medium, strong,
  double); `light` and older phones use a one-shot (10, 20, 40, 80 ms; amplitude 70,
  70, 150, 255 when the vibrator has amplitude control) or a 30-60-30 ms
  waveform for `double`. No vibrator or an unknown effect is `unavailable`.
  Stopped by `release` like `vibrate`.
- `EventChannel('app.spectra/gps')`: while listened,
  `LocationManager.requestLocationUpdates(GPS_PROVIDER, 1 s)` and a
  `GnssStatus.Callback`; an event
  `{latitude, longitude, accuracyM, satellitesVisible, satellitesUsed,
  satellites: [{azimuth, elevation, used}]}` on each location and each
  satellite report (the position stays `null` before the first fix, the
  counts already move; `accuracyM` is `null` when the fix has none).
  `satellites` has one entry per `GnssStatus` satellite (`azimuth` and
  `elevation` in degrees from `getAzimuthDegrees` / `getElevationDegrees`,
  `used` from `usedInFix`); the radar draws them there. A phone whose GNSS
  does not flag satellites as used (the emulator) reports
  `satellitesUsed: 0` next to a fix: the app then hides the "in use" chip. GPS provider off: error `unavailable` and the stream ends;
  `ACCESS_FINE_LOCATION` missing: error `permission`.
- `EventChannel('app.spectra/bluetooth')`: while listened, a
  `BluetoothLeScanner` scan and a classic `startDiscovery()` run together for
  12 s. It sends a list `[{name: String?, address: String, rssi: int?, kind}]`,
  strongest first, on each change (at most every 400 ms), then once more and
  `endOfStream` when the time is up (`cancel` stops both scans at once).
  `address` is masked on the native side (`••:••:••:DD:EE:FF`, only the last
  three bytes); `name` comes from the advertisement (`scanRecord.deviceName`)
  or the discovery broadcast (`EXTRA_NAME`), so `BLUETOOTH_CONNECT` is not
  needed; `kind` is `audio`, `speaker`, `wearable`, `phone`, `computer`,
  `peripheral`, `health` (from the `EXTRA_CLASS` major/minor device class),
  `lowEnergy` (seen only by the LE scan, which has no class) or `other`.
  Needs `BLUETOOTH_SCAN` on Android 12+, `ACCESS_FINE_LOCATION` before it;
  every call is guarded by `checkSelfPermission` and a missing one errors
  with `permission`. Adapter off or absent: error `unavailable`. The method
  `bluetoothNeedsLocation` on `app.spectra/signals` answers `true` before
  Android 12, so Dart asks the location permission instead of
  `BLUETOOTH_SCAN` (the plugin reads it as granted there).
- `EventChannel('app.spectra/sim')`: while listened, every 2 s a list with
  one `{slot: int, carrier: String?, technology: '2G'|'3G'|'4G'|'5G'?,
  dbm: int?, roaming: bool?, esim: bool?}` per active subscription
  (`SubscriptionManager`, `TelephonyManager.createForSubscriptionId`; `dbm`
  from `signalStrength` on API 29+, a sentinel or non-negative value is
  `null`; `esim` from `isEmbedded` on API 28+). A list equal to the last one
  is not sent again; an empty list means no SIM. `READ_PHONE_STATE` missing:
  error `permission` and the stream ends.
- `EventChannel('app.spectra/power')`: `'screenOff'` and `'screenOn'` from a
  runtime-registered `ACTION_SCREEN_OFF` / `ACTION_SCREEN_ON` receiver while
  listened. It is not released on an Activity pause (the screen turning off
  pauses it); only cancelling or destroying stops it.
- Compass, gyroscope and orientation have no native side of their own: Dart
  derives them from the `sensors` stream (`magnetometer`, `gravity` with the
  `accelerometer` as fallback, `gyroscope`) in `domain/entities/
  motion_readings.dart` (`compassFrom`, `compassAccuracy`, `orientationFrom`).
  Three events in a row without the sensor end the stream with
  `UnavailableException`.
- Lifecycle: `SignalChannels.release` (Activity destroy, engine detach)
  stops the streams and answers a pending scan or camera call. Dart cancels
  the streams when a test is left or covered.

## Android manifest

Normal permissions: `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`,
`BLUETOOTH` and `BLUETOOTH_ADMIN` (maxSdk 30), `CHANGE_WIFI_STATE`, `NFC`, `VIBRATE`, `USE_BIOMETRIC`, `MODIFY_AUDIO_SETTINGS`, plus `<queries>` for the launcher intent.
Runtime permissions, asked in context on the Network tab and never at launch:
`ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` (Wi-Fi name) and
`READ_PHONE_STATE` (network type, SIM signal). Until granted, those fields stay null.
`RECORD_AUDIO` is runtime too, asked by Dart for the microphone test. The
location permission is asked in context by the Wi-Fi and GPS tests, the phone
permission by the SIM signal test.
History service: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`
(normal) and `POST_NOTIFICATIONS` (runtime on API 33+); `<service
.device.HistoryService>` with `foregroundServiceType="specialUse"`, not
exported, subtype property "device health monitoring charts".

## iOS

Not implemented: the channel is absent and Dart shows an "unavailable on
this system" state.

## Permissions

Dart asks through `permission_handler`, always after the app's own dialog
(`AppPermissionDialog`); "Not now" is remembered (`perm.declined.<name>`), a
permanent refusal offers "Open settings", and coming back from the settings
re-checks. Native only reads and answers `permission` when one is missing.

| Feature | Permission (API) | Asked | Without it |
|---|---|---|---|
| Home | `POST_NOTIFICATIONS` (33+) | on opening the Home | history service runs, notification hidden |
| Network tab | `ACCESS_FINE_LOCATION` | on opening the tab | Wi-Fi name "—" |
| Network tab | `READ_PHONE_STATE` (technology needs it on 30+) | after the location prompt | mobile technology "—" |
| Sensors tab | `ACTIVITY_RECOGNITION` (29+, only if a step counter exists) | on opening the tab | steps "—" |
| Wi-Fi, GPS tests | `ACCESS_FINE_LOCATION` | before the test runs | blocked state with the action |
| SIM test | `READ_PHONE_STATE` | before the test runs | blocked state with the action |
| Microphone test | `RECORD_AUDIO` | on "Gravar" | blocked state with the action |
| Bluetooth tile | none: `BluetoothAdapter.isEnabled` needs no permission on any API, and the app opens the system settings to turn it on | | |
| Bluetooth test (scan) | `BLUETOOTH_SCAN` (31+, declared `neverForLocation`); `ACCESS_FINE_LOCATION` before it | before the scan runs | blocked state with the action |
| Camera test | none: `ACTION_IMAGE_CAPTURE` runs in the camera app | | |
| Torch, vibration, fingerprint, NFC, Apps list | normal permissions only (`VIBRATE`, `USE_BIOMETRIC`, `NFC`; the launcher `<queries>` entry lists apps) | | |

`BLUETOOTH_CONNECT` and `NEARBY_WIFI_DEVICES` are not declared: nothing
reads the adapter name or bonded devices (the scan takes names from the
advertisement), and the Wi-Fi name and scan results are already covered by the location
permission (declaring them would add a prompt with no extra data). Add
`BLUETOOTH_CONNECT` the day the app reads the adapter name or bonded devices.

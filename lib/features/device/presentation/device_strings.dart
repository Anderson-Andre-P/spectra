import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'device_strings_en.dart';
import 'device_strings_es.dart';
import 'device_strings_pt.dart';

/// User-facing copy of the device feature, one implementation per language.
/// Non-words (the dash and the app name) stay constants.
abstract class DeviceStrings {
  const DeviceStrings();

  static DeviceStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const DeviceStringsPt(),
        AppLanguage.enUs => const DeviceStringsEn(),
        AppLanguage.es => const DeviceStringsEs(),
      };

  // Shared
  static const unavailable = '—';

  /// The unit of a camera's resolution; the same in every language.
  static const megapixels = 'MP';
  String get yes;
  String get no;
  String get supported;
  String get notSupported;
  String get enabled;
  String get disabled;
  String get retry;
  String get errorTitle;
  String get noReading;

  // Home
  static const appName = 'Spectra';
  String get yourDevice;
  String get settings;
  String ram(String size);
  String api(int level);
  String android(String version);
  String cores(int n);
  String homeSubtitle(String model, String android, String? uptime);
  String get cpu;
  String get gpu;
  String get ramLabel;
  String get battery;
  String get temperature;
  String get storage;
  String ofTotal(String total);

  // Hardware list
  String get hardwareTitle;
  String get memory;
  String get display;
  String get camera;
  String get thermal;

  // Detail titles
  String get cpuCores;
  String get sensors;
  String get systemTitle;

  // CPU
  String get chipset;
  String get architecture;
  String get coresLabel;
  String get governor;
  String get frequency;
  String get abis;
  String get cpuUsageChart;

  /// The chart title when the usage is estimated from the cores' speed.
  String get cpuLoadChart;

  /// The CPU label when only this app's own use can be read.
  String get cpuOwn;

  /// The chart title when only this app's own use can be read.
  String get cpuOwnChart;

  /// The caption under the CPU reading when it is only this app's own use.
  String get cpuOwnCaption;
  String get perCoreFrequency;
  String seeAllCores(int n);
  String get bit64;
  String get bit32;
  String coreName(int index, String? model);
  String get coreOffline;

  // GPU
  String get usage;
  String get renderer;
  String get vendor;
  String get openGl;
  String get vulkan;
  String get glExtensions;
  String get gpuUsageChart;
  String maxFrequency(String value);

  // Memory
  String get swap;
  String get totalRam;
  String get inUse;
  String get cached;
  String get available;
  String get perAppLimit;
  String get type;
  String get speed;
  String get jvmHeap;

  // Storage
  String get used;
  String get free;
  String percentAvailable(String percent);
  String get fileSystem;
  String get encryption;
  String get sdCard;
  String get notAvailable;

  // Battery
  String get level;
  String get health;
  String get voltage;
  String get current;
  String get power;
  String get currentCapacity;
  String get designCapacity;
  String get technology;
  String get cycles;
  String get charging;
  String get discharging;
  String get full;
  String get notCharging;
  String get unknown;
  String healthValue(String state, String? percent);
  String get healthGood;
  String get healthOverheat;
  String get healthDead;
  String get healthOverVoltage;
  String get healthFailure;
  String get healthCold;

  // Display
  String get resolution;
  String get density;
  String get refreshRate;
  String get hdr;
  String get size;
  String get aspectRatio;
  String get colorGamut;
  String get wideGamut;
  String get standardGamut;
  String get brightness;
  String get screenTimeout;
  String get noHdr;
  String inches(String v);

  // Camera
  String get main;
  String get front;
  String back(int n);
  String get maxVideo;
  String get raw;
  String get flash;
  String get camera2Api;
  String get ois;
  String get levelLegacy;
  String get levelLimited;
  String get levelFull;
  String get level3;
  String get levelExternal;

  // Thermal
  String get surface;
  String zone(String name);
  String get cpuTemperatureChart;
  String get thermalStatus;
  String get throttling;
  String get monitoredZones;
  String get active;
  String get inactive;
  String get thermalNone;
  String get thermalLight;
  String get thermalModerate;
  String get thermalSevere;
  String get thermalCritical;
  String get thermalEmergency;
  String get thermalShutdown;

  // Sensors
  String get accelerometer;
  String get gyroscope;
  String get magnetometer;
  String get light;
  String get proximity;
  String get barometer;
  String get ambientTemperature;
  String get gravity;
  String get steps;
  String get totalSensors;

  // System tabs
  String get tabSystemInfo;
  String get tabDevice;
  String get tabNetwork;
  String get tabWireless;
  String get tabApps;
  String get tabTests;

  // System
  String get androidLabel;
  String get apiLevel;
  String get securityPatch;
  String get kernel;
  String get build;
  String get bootloader;
  String get root;
  String get selinux;
  String get playServices;
  String get webView;
  String get uptime;
  String get locked;
  String get unlocked;
  String get detected;
  String get notDetected;
  String get enforcing;
  String get permissive;

  // Device
  String get model;
  String get manufacturer;
  String get codename;
  String get board;
  String get hardware;
  String get brand;
  String get buildType;
  String get androidId;
  String get language;
  String get timeZone;

  // Network
  String get wifi;
  String get cellular;
  String get network;
  String get signal;
  String get linkSpeed;
  String get standard;
  String get localIp;
  String get dns;
  String get carrier;
  String get notConnected;
  String get signalExcellent;
  String get signalGood;
  String get signalFair;
  String get signalPoor;
  String channelOf(String freq, int channel);

  // Wireless
  String get bluetooth;
  String get nfc;
  String get uwb;
  String get gnss;
  String get usb;
  String get sim;
  String get wifiDirect;
  String get infrared;
  String get usbHost;
  String get usbAccessory;
  String simSlots(int n, bool esim);

  // Apps
  String get appsEmptyTitle;
  String get appsEmptyMessage;
  String appSubtitle(String? version, int? target, String? size);

  // Permission notices
  String get locationNoticeTitle;
  String get locationNoticeBody;
  String get phoneNoticeTitle;
  String get phoneNoticeBody;
  String get notificationNoticeTitle;
  String get notificationNoticeBody;
  String get microphoneNoticeTitle;
  String get microphoneNoticeBody;
  String get activityNoticeTitle;
  String get activityNoticeBody;
  String get permissionAllow;
  String get permissionNotNow;
  String get permissionOpenSettings;
  String get enableLocation;
  String get allowLocationForName;
  String get allowPhoneForType;
  String get enableLocationForName;
  String get openSettingsForLocation;
  String get openSettingsForPhone;

  // Detail charts
  String chartCaption(String min, String max, String window);
  String chartSemantics(String title, String value, String caption);
  String get windowMinute;
  String get windowTenMinutes;
  String get axisMinute;
  String get axisTenMinutes;
  String get axisNow;
  String get collectingData;

  // Redesigned detail pages
  /// The LIVE pill of a hero card.
  String get live;

  /// The hardware list's search button, its field's hint and its empty state.
  String get searchHardware;
  String get noMatches;

  /// `28 active`, under the sensors tile of the hardware list.
  String sensorsActive(int n);

  /// Title of the Home's accelerometer tile.
  String get motion;

  /// The short label of a temperature in a box ("TEMP").
  String get tempShort;

  /// What the figures of the per-core bars are (end of the card's title).
  String get loadAndClock;

  /// Title of the per-core live bars card.
  String get coresLive;

  /// Title of the load-by-cluster chart.
  String get loadByCluster;
  String get clusterPrime;
  String get clusterPerformance;
  String get clusterEfficiency;

  /// `3 clusters`.
  String clusters(int n);

  /// `cluster` / `clusters`: the word beside the cluster count.
  String clusterUnit(int n);

  /// Label of the cores that are on (`4 of 4`) and of the clock range.
  String get onlineCores;
  String onlineOf(int online, int total);
  String get scaling;

  /// Label of an average (the cores page hero).
  String get average;

  /// Title of the memory composition card.
  String get composition;
  String get zramSwap;
  String get graphicsStack;
  String get gpuClock;

  /// `mín. 500 MHz · máx. 2.910 MHz`.
  String minMax(String min, String max);

  /// `8 de 9 online`.
  String coresOnline(int online, int total);

  // Redesigned hardware pages
  String get internal;
  String timeRemaining(String time);
  String timeToFull(String time);
  String get charger;
  String get pluggedAc;
  String get pluggedUsb;
  String get pluggedWireless;
  String get notPlugged;
  String pixels(int n);
  String get rearCameras;
  String frontCameras(int n);
  String hardwareLevel(String level);
  String millimeters(String value);
  String get sensorsAvailable;
  String get liveReadings;
  String usedUnit(String unit);
  String get zonesShort;
  String get noThrottling;
  String get healthShort;
  String get capacityShort;
  String get designShort;
  String get dischargeLegend;
  String get chargeLegend;
  String get panel;
  String get adaptiveBrightness;
  String get on;
  String get off;
  String pixelsPerInch(String n);
  String peakNits(String n);
  String refreshRange(String low, String high);
  String diagonal(String inches);
  String get heatLoad;
  String heatLoadValue(String percent);
  String get ultrawide;
  String get telephoto;
  String camerasCount(int n);
  String camera2Level(String level);
  String get autofocus;
  String get fixedFocus;
  String get manualSensor;
  String get burst;
  String get hdrCapture;
  String degrees(String value);
  String get andMore;
}

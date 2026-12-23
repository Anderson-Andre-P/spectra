import 'dart:async';

import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device_tests/domain/entities/hardware_readings.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_hardware_repository.dart';

/// A controllable hardware port: set the fields, push into the controllers.
class FakeHardware implements TestHardwareRepository {
  final commands = <OutputCommand>[];
  Object? runError;

  final recordController = StreamController<RecordingLevel>();
  var played = 0;
  var discarded = 0;
  Object? playError;

  BiometricOutcome outcome = BiometricOutcome.success;
  Object? authError;
  BiometricPromptText? prompt;

  final keysController = StreamController<VolumeKey>.broadcast();
  var keyListens = 0;
  final headphonesController = StreamController<bool>.broadcast();
  final sensorsController = StreamController<SensorSample>.broadcast();

  double? proximityMax = 5;
  Object? proximityError;
  ChargingReading chargingNow = const ChargingReading(plugged: false);
  Object? chargingError;
  bool? bluetooth = true;

  @override
  Future<void> run(OutputCommand c) async {
    commands.add(c);
    final error = runError;
    if (error != null) throw error;
  }

  @override
  Stream<RecordingLevel> record() => recordController.stream;

  @override
  Future<void> playRecording() async {
    played++;
    final error = playError;
    if (error != null) throw error;
  }

  @override
  Future<void> discardRecording() async => discarded++;

  @override
  Future<BiometricOutcome> authenticate(BiometricPromptText t) async {
    prompt = t;
    final error = authError;
    if (error != null) throw error;
    return outcome;
  }

  @override
  Stream<VolumeKey> volumeKeys() {
    keyListens++;
    return keysController.stream;
  }

  @override
  Stream<bool> headphones() => headphonesController.stream;

  @override
  Stream<SensorSample> sensors() => sensorsController.stream;

  @override
  Future<double?> proximityMaxCm() async {
    final error = proximityError;
    if (error != null) throw error;
    return proximityMax;
  }

  @override
  Future<ChargingReading> charging() async {
    final error = chargingError;
    if (error != null) throw error;
    return chargingNow;
  }

  @override
  Future<bool?> bluetoothOn() async => bluetooth;
}

const unavailableError = UnavailableException('no native side');

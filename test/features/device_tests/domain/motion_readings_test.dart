import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/domain/entities/motion_readings.dart';
import 'package:spectra/features/device_tests/domain/entities/signal_readings.dart';

void main() {
  group('compassFrom', () {
    const flat = (x: 0.0, y: 0.0, z: 9.8);

    test('the top of a flat phone pointing north reads 0', () {
      final r = compassFrom((x: 0, y: 25, z: -40), flat)!;
      expect(r.headingDeg, closeTo(0, 0.01));
      expect(r.cardinal, 'N');
    });

    test('pointing east reads 90', () {
      final r = compassFrom((x: -25, y: 0, z: -40), flat)!;
      expect(r.headingDeg, closeTo(90, 0.01));
      expect(r.cardinal, 'E');
    });

    test('pointing south reads 180 and west 270', () {
      expect(
        compassFrom((x: 0, y: -25, z: -40), flat)!.headingDeg,
        closeTo(180, 0.01),
      );
      expect(
        compassFrom((x: 25, y: 0, z: -40), flat)!.headingDeg,
        closeTo(270, 0.01),
      );
    });

    test('the field strength is the vector length', () {
      expect(
        compassFrom((x: 0, y: 30, z: -40), flat)!.fieldUt,
        closeTo(50, 0.001),
      );
    });

    test('no field, no gravity or a vertical field give nothing', () {
      expect(compassFrom((x: 0, y: 0, z: 0), flat), isNull);
      expect(compassFrom((x: 0, y: 25, z: -40), (x: 0, y: 0, z: 0)), isNull);
      expect(compassFrom((x: 0, y: 0, z: -40), flat), isNull);
    });
  });

  group('compassAccuracy', () {
    test('buckets the strength', () {
      expect(compassAccuracy(48), CompassAccuracy.high);
      expect(compassAccuracy(20), CompassAccuracy.medium);
      expect(compassAccuracy(75), CompassAccuracy.medium);
      expect(compassAccuracy(12), CompassAccuracy.low);
      expect(compassAccuracy(120), CompassAccuracy.low);
    });
  });

  group('orientationFrom', () {
    test('tells which side is down', () {
      expect(
        orientationFrom((x: 0, y: 9.8, z: 0.5)),
        ScreenOrientation.portrait,
      );
      expect(
        orientationFrom((x: 0, y: -9.8, z: 0.5)),
        ScreenOrientation.reversePortrait,
      );
      expect(
        orientationFrom((x: 9.8, y: 0.2, z: 0.5)),
        ScreenOrientation.landscapeLeft,
      );
      expect(
        orientationFrom((x: -9.8, y: 0.2, z: 0.5)),
        ScreenOrientation.landscapeRight,
      );
    });

    test('a phone lying down is flat', () {
      expect(orientationFrom((x: 0.3, y: 0.4, z: 9.7)), ScreenOrientation.flat);
      expect(
        orientationFrom((x: 0.3, y: 0.4, z: -9.7)),
        ScreenOrientation.flat,
      );
    });
  });

  test('GyroReading.rate is the vector length', () {
    expect(const GyroReading(x: 3, y: 4, z: 0).rate, 5);
  });

  test('WifiNetwork.bandGhz comes from the frequency', () {
    expect(const WifiNetwork(frequencyMhz: 2437).bandGhz, 2.4);
    expect(const WifiNetwork(frequencyMhz: 5180).bandGhz, 5);
    expect(const WifiNetwork(frequencyMhz: 5955).bandGhz, 6);
    expect(const WifiNetwork().bandGhz, isNull);
  });

  test('GpsReading.hasFix needs both coordinates', () {
    expect(const GpsReading(latitude: 1).hasFix, isFalse);
    expect(const GpsReading(latitude: 1, longitude: 2).hasFix, isTrue);
  });
}

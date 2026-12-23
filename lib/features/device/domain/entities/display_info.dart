import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// The screen.
final class DisplayInfo extends Equatable {
  const DisplayInfo({
    this.widthPx,
    this.heightPx,
    this.densityDpi,
    this.xdpi,
    this.ydpi,
    this.refreshRateHz,
    this.supportedRefreshRatesHz = const [],
    this.hdrTypes = const [],
    this.isWideColorGamut,
    this.brightnessPercent,
    this.adaptiveBrightness,
    this.peakLuminanceNits,
    this.screenTimeoutMs,
  });

  final int? widthPx;
  final int? heightPx;
  final int? densityDpi;
  final double? xdpi;
  final double? ydpi;
  final double? refreshRateHz;
  final List<double> supportedRefreshRatesHz;

  /// `hdr10`, `hdr10_plus`, `dolby_vision`, `hlg`.
  final List<String> hdrTypes;
  final bool? isWideColorGamut;
  final double? brightnessPercent;

  /// Whether the brightness follows the ambient light.
  final bool? adaptiveBrightness;

  /// The panel's peak luminance in nits, from the HDR capabilities; `null`
  /// when the phone does not state it.
  final double? peakLuminanceNits;
  final int? screenTimeoutMs;

  /// Diagonal in inches, from the pixel count and the physical dpi.
  double? get diagonalInches {
    final (w, h, x, y) = (widthPx, heightPx, xdpi, ydpi);
    if (w == null || h == null || x == null || y == null || x <= 0 || y <= 0) {
      return null;
    }
    return math.sqrt(math.pow(w / x, 2) + math.pow(h / y, 2));
  }

  /// Aspect ratio reduced to the nearest common form, as `20:9`.
  /// Pixels per inch, from the physical density of both axes.
  double? get pixelsPerInch {
    final (x, y) = (xdpi, ydpi);
    if (x == null || y == null || x <= 0 || y <= 0) return null;
    return math.sqrt(x * y);
  }

  String? get aspectRatio {
    final (w, h) = (widthPx, heightPx);
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    final long = math.max(w, h) / math.min(w, h);
    return '${(long * 9).round()}:9';
  }

  /// `xxxhdpi`, `xxhdpi`… for [densityDpi].
  String? get densityBucket {
    final d = densityDpi;
    if (d == null) return null;
    return switch (d) {
      < 140 => 'ldpi',
      < 200 => 'mdpi',
      < 280 => 'hdpi',
      < 360 => 'xhdpi',
      < 440 => 'xxhdpi',
      _ => 'xxxhdpi',
    };
  }

  @override
  List<Object?> get props => [
    widthPx,
    heightPx,
    densityDpi,
    xdpi,
    ydpi,
    refreshRateHz,
    supportedRefreshRatesHz,
    hdrTypes,
    isWideColorGamut,
    brightnessPercent,
    adaptiveBrightness,
    peakLuminanceNits,
    screenTimeoutMs,
  ];
}

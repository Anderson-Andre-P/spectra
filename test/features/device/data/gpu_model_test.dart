import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/gpu_model.dart';

void main() {
  test('parses the gpu section', () {
    final gpu = gpuFromMap({
      'renderer': 'Mali-G715',
      'vendor': 'ARM',
      'glEsVersion': '3.2',
      'glExtensionCount': 212,
      'usagePercent': 24,
      'frequencyMhz': 848.0,
    });
    expect(gpu.renderer, 'Mali-G715');
    expect(gpu.glExtensionCount, 212);
    expect(gpu.usagePercent, 24);
    expect(gpu.frequencyMhz, 848);
  });

  test('unpacks the vulkan version', () {
    final packed = (1 << 22) | (3 << 12) | 128;
    expect(gpuFromMap({'vulkanVersionInt': packed}).vulkanVersion, '1.3.128');
    expect(gpuFromMap({'vulkanVersionInt': 0}).vulkanVersion, isNull);
    expect(gpuFromMap({}).vulkanVersion, isNull);
  });
}

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/hardware/data/hardware_profiler.dart';
import 'package:nous/features/hardware/domain/hardware_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses a complete native hardware snapshot', () {
    final profile = HardwareProfile.fromMap(_snapshot());

    expect(profile.androidSdkInt, 36);
    expect(profile.memory.totalBytes, 8 * 1024 * 1024 * 1024);
    expect(profile.cpu.performanceCoreCount, 2);
    expect(profile.cpu.features, containsAll(['asimddp', 'i8mm']));
    expect(profile.vulkan.major, 1);
    expect(profile.vulkan.minor, 3);
    expect(profile.vulkan.tier, VulkanTier.version12OrNewer);
    expect(profile.vulkan.hardwareLevel, 0);
    expect(profile.thermalStatus, ThermalStatus.light);
  });

  test(
    'keeps performance-core count unknown without complete frequency data',
    () {
      final raw = _snapshot();
      final cpu = Map<Object?, Object?>.from(raw['cpu']! as Map);
      final cores = (cpu['cores']! as List)
          .map((value) => Map<Object?, Object?>.from(value as Map))
          .toList();
      cores[0]['maxFrequencyKhz'] = null;
      cpu['cores'] = cores;
      raw['cpu'] = cpu;

      expect(HardwareProfile.fromMap(raw).cpu.performanceCoreCount, isNull);
    },
  );

  test('counts Big and Prime clusters above the efficiency cluster', () {
    final raw = _snapshot();
    final cpu = Map<Object?, Object?>.from(raw['cpu']! as Map);
    cpu['cores'] = [
      {'id': 0, 'maxFrequencyKhz': 1800000},
      {'id': 1, 'maxFrequencyKhz': 1800000},
      {'id': 2, 'maxFrequencyKhz': 2400000},
      {'id': 3, 'maxFrequencyKhz': 3200000},
    ];
    raw['cpu'] = cpu;

    expect(HardwareProfile.fromMap(raw).cpu.performanceCoreCount, 2);
  });

  test('rejects inconsistent or impossible capacity data', () {
    final inconsistentCpu = _snapshot();
    final cpu = Map<Object?, Object?>.from(inconsistentCpu['cpu']! as Map);
    cpu['logicalCoreCount'] = 5;
    inconsistentCpu['cpu'] = cpu;
    expect(
      () => HardwareProfile.fromMap(inconsistentCpu),
      throwsFormatException,
    );

    final impossibleMemory = _snapshot();
    final memory = Map<Object?, Object?>.from(
      impossibleMemory['memory']! as Map,
    );
    memory['availableBytes'] = 9 * 1024 * 1024 * 1024;
    impossibleMemory['memory'] = memory;
    expect(
      () => HardwareProfile.fromMap(impossibleMemory),
      throwsFormatException,
    );

    final missingAbi = _snapshot()..['supportedAbis'] = <String>[];
    expect(() => HardwareProfile.fromMap(missingAbi), throwsFormatException);
  });

  test('hardware profiler requests one atomic native snapshot', () async {
    const channel = MethodChannel('com.nous.agent/hardware-test');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return _snapshot();
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final profile = await const HardwareProfiler(channel: channel).snapshot();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'snapshot');
    expect(profile.model, 'SM-X115');
  });
}

Map<Object?, Object?> _snapshot() => {
  'capturedAtEpochMs': 1796270400000,
  'androidSdkInt': 36,
  'manufacturer': 'Samsung',
  'model': 'SM-X115',
  'socModel': 'Test SoC',
  'supportedAbis': ['arm64-v8a', 'armeabi-v7a'],
  'memory': {
    'totalBytes': 8 * 1024 * 1024 * 1024,
    'availableBytes': 4 * 1024 * 1024 * 1024,
    'lowMemoryThresholdBytes': 512 * 1024 * 1024,
    'lowMemory': false,
    'lowRamDevice': false,
  },
  'storage': {
    'totalBytes': 128 * 1024 * 1024 * 1024,
    'availableBytes': 64 * 1024 * 1024 * 1024,
  },
  'cpu': {
    'logicalCoreCount': 4,
    'cores': [
      {'id': 0, 'maxFrequencyKhz': 1800000},
      {'id': 1, 'maxFrequencyKhz': 1800000},
      {'id': 2, 'maxFrequencyKhz': 2800000},
      {'id': 3, 'maxFrequencyKhz': 2800000},
    ],
    'features': ['asimd', 'asimddp', 'i8mm'],
  },
  'vulkan': {
    'supported': true,
    'apiVersion': (1 << 22) | (3 << 12),
    'hardwareLevel': 0,
  },
  'thermalStatus': 'light',
};

import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/hardware/domain/hardware_profile.dart';
import 'package:nous/features/local_models/domain/model_catalog.dart';
import 'package:nous/features/local_models/domain/model_fit.dart';

void main() {
  const policy = ModelFitPolicy(computeOverheadBytes: 0);

  group('ModelFitPolicy', () {
    test('keeps the exact 65 percent boundary optimal', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 650),
        _hardware(),
      );

      expect(result.tier, ModelFitTier.optimal);
      expect(result.requestedMemoryRatio, 0.65);
    });

    test('keeps the exact 80 percent boundary tight and caps context', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 800),
        _hardware(),
        requestedContextTokens: 4096,
      );

      expect(result.tier, ModelFitTier.tight);
      expect(result.requestedMemoryRatio, 0.8);
      expect(result.effectiveContextTokens, 2048);
      expect(result.unloadBeforeActuate, isTrue);
    });

    test('blocks memory above 80 percent', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 801),
        _hardware(),
      );

      expect(result.tier, ModelFitTier.unsupported);
      expect(result.issues, contains(ModelFitIssue.insufficientMemory));
    });

    test('requires 1.5 times the artifact size in free storage', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 600),
        _hardware(availableStorageBytes: 899),
      );

      expect(result.requiredStorageBytes, 900);
      expect(result.tier, ModelFitTier.unsupported);
      expect(result.issues, contains(ModelFitIssue.insufficientStorage));
    });

    test('can skip download headroom for a file already on device', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 600),
        _hardware(availableStorageBytes: 0),
        enforceStorageHeadroom: false,
      );

      expect(result.tier, ModelFitTier.optimal);
      expect(result.issues, isNot(contains(ModelFitIssue.insufficientStorage)));
    });

    test('rejects non-arm64 devices and unavailable runtimes', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 100, runtimeReady: false),
        _hardware(supportedAbis: const ['x86_64']),
      );

      expect(result.tier, ModelFitTier.unsupported);
      expect(
        result.issues,
        containsAll([
          ModelFitIssue.arm64Required,
          ModelFitIssue.runtimeUnavailable,
        ]),
      );
    });

    test('reports temporary memory and thermal pressure separately', () {
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 600),
        _hardware(
          availableMemoryBytes: 500,
          thermalStatus: ThermalStatus.moderate,
        ),
      );

      expect(result.tier, ModelFitTier.optimal);
      expect(result.isDeviceCompatible, isTrue);
      expect(result.canLoadNow, isFalse);
      expect(
        result.issues,
        containsAll([
          ModelFitIssue.memoryPressure,
          ModelFitIssue.thermalPressure,
        ]),
      );
    });

    test('requires unload-before-actuate on devices with at most 6 GiB', () {
      final sixGib = 6 * 1024 * 1024 * 1024;
      final result = policy.evaluate(
        _artifact(fileSizeBytes: 100),
        _hardware(
          totalMemoryBytes: sixGib,
          availableMemoryBytes: sixGib,
          totalStorageBytes: sixGib,
          availableStorageBytes: sixGib,
        ),
      );

      expect(result.unloadBeforeActuate, isTrue);
    });
  });

  test(
    'catalog only discovers runtime-ready artifacts that fit the device',
    () {
      const gib = 1024 * 1024 * 1024;
      final models = ModelCatalog.discoverable(
        _hardware(
          totalMemoryBytes: 4 * gib,
          availableMemoryBytes: 3 * gib,
          totalStorageBytes: 32 * gib,
          availableStorageBytes: 10 * gib,
        ),
      );

      expect(models.map((model) => model.id), [
        'preset_smollm2_360m',
        'preset_qwen25_05b',
        'preset_qwen3_06b',
      ]);
      expect(
        models.expand((model) => model.roles),
        containsAll([ModelRole.quickTasks, ModelRole.assistant]),
      );
    },
  );
}

ModelArtifact _artifact({
  required int fileSizeBytes,
  bool runtimeReady = true,
}) => ModelArtifact(
  id: 'test',
  displayName: 'Test',
  publisher: 'Test',
  repository: 'test/test',
  fileName: 'test.gguf',
  fileSizeBytes: fileSizeBytes,
  quantization: 'Q4_K_M',
  roles: const [ModelRole.assistant],
  summary: 'Test model',
  sourceUrl: 'https://example.com',
  defaultContextTokens: 2048,
  kvCacheBytesPerToken: 0,
  runtimeReady: runtimeReady,
);

HardwareProfile _hardware({
  int totalMemoryBytes = 1000,
  int? availableMemoryBytes,
  int totalStorageBytes = 10000,
  int? availableStorageBytes,
  List<String> supportedAbis = const ['arm64-v8a'],
  ThermalStatus thermalStatus = ThermalStatus.none,
}) => HardwareProfile(
  capturedAt: DateTime.utc(2026),
  androidSdkInt: 35,
  manufacturer: 'Test',
  model: 'Device',
  socModel: 'Test SoC',
  supportedAbis: supportedAbis,
  memory: MemoryProfile(
    totalBytes: totalMemoryBytes,
    availableBytes: availableMemoryBytes ?? totalMemoryBytes,
    lowMemoryThresholdBytes: 0,
    lowMemory: false,
    lowRamDevice: false,
  ),
  storage: StorageProfile(
    totalBytes: totalStorageBytes,
    availableBytes: availableStorageBytes ?? totalStorageBytes,
  ),
  cpu: CpuProfile(
    logicalCoreCount: 1,
    cores: const [CpuCoreProfile(id: 0, maxFrequencyKhz: 1000)],
    features: const {'asimd'},
  ),
  vulkan: const VulkanProfile(supported: false),
  thermalStatus: thermalStatus,
);

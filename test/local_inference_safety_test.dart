import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/hardware/domain/hardware_profile.dart';
import 'package:nous/features/local_models/domain/gguf_metadata.dart';
import 'package:nous/features/local_models/domain/local_inference_safety.dart';
import 'package:nous/features/local_models/domain/model_fit.dart';

void main() {
  const policy = LocalInferenceSafetyPolicy(
    fitPolicy: ModelFitPolicy(computeOverheadBytes: 0),
  );

  test('creates a CPU-safe plan from measured performance cores', () {
    final plan = policy.evaluate(
      metadata: _metadata(),
      fileSizeBytes: 100,
      modelName: 'qwen2.5-test-q4_k_m.gguf',
      requestedContextTokens: 4096,
      hardware: _hardware(),
    );

    expect(plan.canLoadNow, isTrue);
    expect(plan.threads, 2);
    expect(plan.promptFormat, 'chatml');
  });

  test('fails closed when performance-core evidence is incomplete', () {
    final plan = policy.evaluate(
      metadata: _metadata(),
      fileSizeBytes: 100,
      modelName: 'qwen2.5-test-q4_k_m.gguf',
      requestedContextTokens: 2048,
      hardware: _hardware(measuredClusters: false),
    );

    expect(plan.threads, 2);
  });

  test('blocks unsupported quantization and ambiguous prompt formats', () {
    final plan = policy.evaluate(
      metadata: _metadata(fileType: 17),
      fileSizeBytes: 100,
      modelName: 'renamed-model.gguf',
      requestedContextTokens: 2048,
      hardware: _hardware(),
    );

    expect(plan.canLoadNow, isFalse);
    expect(
      plan.runtimeBlockers,
      containsAll([
        LocalRuntimeBlocker.unsupportedQuantization,
        LocalRuntimeBlocker.unsupportedPromptTemplate,
      ]),
    );
  });

  test('keeps FunctionGemma blocked until its strict template lands', () {
    final plan = policy.evaluate(
      metadata: _metadata(architecture: 'gemma3', fileType: 7),
      fileSizeBytes: 100,
      modelName: 'functiongemma-270m-it-q8_0.gguf',
      requestedContextTokens: 2048,
      hardware: _hardware(),
    );

    expect(plan.canLoadNow, isFalse);
    expect(
      plan.runtimeBlockers,
      contains(LocalRuntimeBlocker.functionGemmaTemplate),
    );
  });

  test('blocks a safe artifact while the device is warm', () {
    final plan = policy.evaluate(
      metadata: _metadata(),
      fileSizeBytes: 100,
      modelName: 'qwen2.5-test-q4_k_m.gguf',
      requestedContextTokens: 2048,
      hardware: _hardware(thermalStatus: ThermalStatus.moderate),
    );

    expect(plan.isDeviceCompatible, isTrue);
    expect(plan.canLoadNow, isFalse);
    expect(plan.fit.issues, contains(ModelFitIssue.thermalPressure));
  });
}

GgufMetadata _metadata({String architecture = 'qwen2', int fileType = 15}) =>
    GgufMetadata(
      version: 3,
      tensorCount: 10,
      metadataCount: 10,
      fileType: fileType,
      architecture: architecture,
      contextLength: 32768,
      blockCount: 2,
      embeddingLength: 16,
      attentionHeadCount: 4,
      attentionHeadCountKv: 2,
      kvCacheBytesPerToken: 0,
    );

HardwareProfile _hardware({
  bool measuredClusters = true,
  ThermalStatus thermalStatus = ThermalStatus.none,
}) => HardwareProfile(
  capturedAt: DateTime.utc(2026),
  androidSdkInt: 35,
  manufacturer: 'Test',
  model: 'Device',
  socModel: 'SoC',
  supportedAbis: const ['arm64-v8a'],
  memory: const MemoryProfile(
    totalBytes: 1000,
    availableBytes: 1000,
    lowMemoryThresholdBytes: 0,
    lowMemory: false,
    lowRamDevice: false,
  ),
  storage: const StorageProfile(totalBytes: 1000, availableBytes: 1000),
  cpu: CpuProfile(
    logicalCoreCount: 4,
    cores: [
      const CpuCoreProfile(id: 0, maxFrequencyKhz: 1000),
      const CpuCoreProfile(id: 1, maxFrequencyKhz: 1000),
      CpuCoreProfile(id: 2, maxFrequencyKhz: measuredClusters ? 2000 : null),
      CpuCoreProfile(id: 3, maxFrequencyKhz: measuredClusters ? 2000 : null),
    ],
    features: const {'asimd'},
  ),
  vulkan: const VulkanProfile(supported: false),
  thermalStatus: thermalStatus,
);

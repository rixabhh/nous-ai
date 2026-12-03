import 'dart:math';

import 'package:nous/features/hardware/domain/hardware_profile.dart';
import 'package:nous/features/local_models/domain/gguf_metadata.dart';
import 'package:nous/features/local_models/domain/model_fit.dart';

enum LocalRuntimeBlocker {
  unsupportedArchitecture,
  unsupportedQuantization,
  unsupportedPromptTemplate,
  functionGemmaTemplate,
}

class LocalLoadPlan {
  const LocalLoadPlan({
    required this.fit,
    required this.runtimeBlockers,
    required this.contextTokens,
    required this.threads,
    required this.promptFormat,
  });

  final ModelFitResult fit;
  final Set<LocalRuntimeBlocker> runtimeBlockers;
  final int contextTokens;
  final int threads;
  final String? promptFormat;

  bool get isDeviceCompatible =>
      runtimeBlockers.isEmpty && fit.isDeviceCompatible;
  bool get canLoadNow => runtimeBlockers.isEmpty && fit.canLoadNow;
}

class LocalInferenceSafetyPolicy {
  const LocalInferenceSafetyPolicy({this.fitPolicy = const ModelFitPolicy()});

  final ModelFitPolicy fitPolicy;

  static const _architectures = {
    'llama',
    'qwen2',
    'qwen3',
    'gemma',
    'gemma2',
    'gemma3',
    'phi2',
    'phi3',
    'mistral',
    'mixtral',
  };
  static const _quantizations = {'Q4_0', 'Q4_K_M', 'Q8_0'};

  LocalLoadPlan evaluate({
    required GgufMetadata metadata,
    required int fileSizeBytes,
    required String modelName,
    required int requestedContextTokens,
    required HardwareProfile hardware,
    bool enforceStorageHeadroom = false,
  }) {
    final normalizedName = modelName.toLowerCase();
    final promptFormat = _promptFormat(normalizedName);
    final blockers = <LocalRuntimeBlocker>{};
    if (!_architectures.contains(metadata.architecture)) {
      blockers.add(LocalRuntimeBlocker.unsupportedArchitecture);
    }
    if (!_quantizations.contains(metadata.quantization)) {
      blockers.add(LocalRuntimeBlocker.unsupportedQuantization);
    }
    if (promptFormat == null) {
      blockers.add(LocalRuntimeBlocker.unsupportedPromptTemplate);
    }
    if (normalizedName.contains('functiongemma')) {
      blockers.add(LocalRuntimeBlocker.functionGemmaTemplate);
    }

    final artifact = ModelArtifact(
      id: 'inspected',
      displayName: modelName,
      publisher: 'Inspected file',
      repository: 'local/local',
      fileName: modelName,
      fileSizeBytes: fileSizeBytes,
      quantization: metadata.quantization,
      roles: const [ModelRole.assistant],
      summary: 'Inspected local model',
      sourceUrl: 'local',
      defaultContextTokens: min(requestedContextTokens, metadata.contextLength),
      kvCacheBytesPerToken: metadata.kvCacheBytesPerToken,
      runtimeReady: blockers.isEmpty,
    );
    final fit = fitPolicy.evaluate(
      artifact,
      hardware,
      requestedContextTokens: artifact.defaultContextTokens,
      enforceStorageHeadroom: enforceStorageHeadroom,
    );

    return LocalLoadPlan(
      fit: fit,
      runtimeBlockers: Set.unmodifiable(blockers),
      contextTokens: fit.effectiveContextTokens,
      threads:
          hardware.cpu.performanceCoreCount ??
          min(2, hardware.cpu.logicalCoreCount),
      promptFormat: promptFormat,
    );
  }
}

String? _promptFormat(String name) {
  if (name.contains('functiongemma')) return 'gemma';
  if (name.contains('qwen') || name.contains('smollm')) return 'chatml';
  if (name.contains('llama-3') ||
      name.contains('llama3') ||
      name.contains('llama_3')) {
    return 'llama3';
  }
  if (name.contains('gemma')) return 'gemma';
  if (name.contains('phi')) return 'phi';
  if (name.contains('mistral') || name.contains('mixtral')) return 'mistral';
  return null;
}

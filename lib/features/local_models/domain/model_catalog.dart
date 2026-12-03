import 'package:nous/features/hardware/domain/hardware_profile.dart';
import 'package:nous/features/local_models/domain/model_fit.dart';

abstract final class ModelCatalog {
  static const artifacts = <ModelArtifact>[
    ModelArtifact(
      id: 'preset_smollm2_360m',
      displayName: 'SmolLM2 360M',
      publisher: 'Hugging Face',
      repository: 'HuggingFaceTB/SmolLM2-360M-Instruct-GGUF',
      fileName: 'smollm2-360m-instruct-q8_0.gguf',
      fileSizeBytes: 386404992,
      quantization: 'Q8_0',
      architecture: 'llama',
      promptFormat: 'chatml',
      roles: [ModelRole.quickTasks, ModelRole.structuredWork],
      summary: 'Fast, compact help for short instructions and extraction.',
      sourceUrl:
          'https://huggingface.co/HuggingFaceTB/SmolLM2-360M-Instruct-GGUF',
      kvCacheBytesPerToken: 40960,
    ),
    ModelArtifact(
      id: 'preset_qwen25_05b',
      displayName: 'Qwen2.5 0.5B',
      publisher: 'Qwen',
      repository: 'Qwen/Qwen2.5-0.5B-Instruct-GGUF',
      fileName: 'qwen2.5-0.5b-instruct-q4_k_m.gguf',
      fileSizeBytes: 491400032,
      quantization: 'Q4_K_M',
      architecture: 'qwen2',
      promptFormat: 'chatml',
      roles: [
        ModelRole.quickTasks,
        ModelRole.assistant,
        ModelRole.structuredWork,
      ],
      summary: 'A balanced local assistant for everyday multilingual work.',
      sourceUrl: 'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF',
      kvCacheBytesPerToken: 12288,
    ),
    ModelArtifact(
      id: 'preset_qwen3_06b',
      displayName: 'Qwen3 0.6B',
      publisher: 'Qwen',
      repository: 'Qwen/Qwen3-0.6B-GGUF',
      fileName: 'Qwen3-0.6B-Q8_0.gguf',
      fileSizeBytes: 639446688,
      quantization: 'Q8_0',
      architecture: 'qwen3',
      promptFormat: 'chatml',
      roles: [ModelRole.assistant, ModelRole.structuredWork],
      summary: 'Higher-quality local reasoning for more involved requests.',
      sourceUrl: 'https://huggingface.co/Qwen/Qwen3-0.6B-GGUF',
      kvCacheBytesPerToken: 57344,
    ),
    ModelArtifact(
      id: 'preset_functiongemma_270m',
      displayName: 'FunctionGemma 270M',
      publisher: 'Google / ggml-org',
      repository: 'ggml-org/functiongemma-270m-it-GGUF',
      fileName: 'functiongemma-270m-it-q8_0.gguf',
      fileSizeBytes: 291557792,
      quantization: 'Q8_0',
      architecture: 'gemma3',
      promptFormat: 'gemma',
      roles: [ModelRole.toolRouting],
      summary: 'A compact specialist for choosing and formatting tool calls.',
      sourceUrl: 'https://huggingface.co/ggml-org/functiongemma-270m-it-GGUF',
      kvCacheBytesPerToken: 11520,
      runtimeReady: false,
    ),
  ];

  static List<ModelArtifact> discoverable(
    HardwareProfile hardware, {
    ModelFitPolicy policy = const ModelFitPolicy(),
  }) => artifacts
      .where(
        (artifact) => policy.evaluate(artifact, hardware).isDeviceCompatible,
      )
      .toList(growable: false);
}

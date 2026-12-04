import 'package:nous/features/hardware/domain/hardware_profile.dart';

enum ModelRole { quickTasks, assistant, structuredWork, toolRouting }

enum ModelFitTier { optimal, tight, unsupported }

enum ModelFitIssue {
  arm64Required,
  insufficientStorage,
  insufficientMemory,
  memoryPressure,
  thermalPressure,
  runtimeUnavailable,
}

class ModelArtifact {
  const ModelArtifact({
    required this.id,
    required this.displayName,
    required this.publisher,
    required this.repository,
    required this.fileName,
    required this.fileSizeBytes,
    required this.quantization,
    required this.roles,
    required this.summary,
    required this.sourceUrl,
    this.architecture,
    this.promptFormat,
    this.defaultContextTokens = 4096,
    this.kvCacheBytesPerToken = 128 * 1024,
    this.runtimeReady = true,
  }) : assert(fileSizeBytes > 0),
       assert(defaultContextTokens > 0),
       assert(kvCacheBytesPerToken >= 0);

  final String id;
  final String displayName;
  final String publisher;
  final String repository;
  final String fileName;
  final int fileSizeBytes;
  final String quantization;
  final List<ModelRole> roles;
  final String summary;
  final String sourceUrl;
  final String? architecture;
  final String? promptFormat;
  final int defaultContextTokens;
  final int kvCacheBytesPerToken;
  final bool runtimeReady;

  String get downloadUrl =>
      'https://huggingface.co/$repository/resolve/main/$fileName';
}

class ModelFitResult {
  const ModelFitResult({
    required this.tier,
    required this.issues,
    required this.requiredMemoryBytes,
    required this.requiredStorageBytes,
    required this.requestedMemoryRatio,
    required this.effectiveContextTokens,
    required this.unloadBeforeActuate,
  });

  final ModelFitTier tier;
  final Set<ModelFitIssue> issues;
  final int requiredMemoryBytes;
  final int requiredStorageBytes;
  final double requestedMemoryRatio;
  final int effectiveContextTokens;
  final bool unloadBeforeActuate;

  bool get isDeviceCompatible =>
      tier != ModelFitTier.unsupported &&
      !issues.contains(ModelFitIssue.runtimeUnavailable);

  bool get canLoadNow =>
      isDeviceCompatible &&
      !issues.contains(ModelFitIssue.memoryPressure) &&
      !issues.contains(ModelFitIssue.thermalPressure);
}

class ModelFitPolicy {
  const ModelFitPolicy({this.computeOverheadBytes = 256 * 1024 * 1024})
    : assert(computeOverheadBytes >= 0);

  final int computeOverheadBytes;

  ModelFitResult evaluate(
    ModelArtifact artifact,
    HardwareProfile hardware, {
    int? requestedContextTokens,
    bool enforceStorageHeadroom = true,
  }) {
    final context = requestedContextTokens ?? artifact.defaultContextTokens;
    if (context <= 0) {
      throw ArgumentError.value(
        context,
        'requestedContextTokens',
        'must be positive',
      );
    }

    final requestedMemory = _requiredMemory(artifact, context);
    final requestedRatio = requestedMemory / hardware.memory.totalBytes;
    final issues = <ModelFitIssue>{};

    if (!hardware.supportedAbis.contains('arm64-v8a')) {
      issues.add(ModelFitIssue.arm64Required);
    }
    if (!artifact.runtimeReady) {
      issues.add(ModelFitIssue.runtimeUnavailable);
    }

    final requiredStorage = (artifact.fileSizeBytes * 3 + 1) ~/ 2;
    if (enforceStorageHeadroom &&
        hardware.storage.availableBytes < requiredStorage) {
      issues.add(ModelFitIssue.insufficientStorage);
    }

    var tier = requestedRatio <= 0.65
        ? ModelFitTier.optimal
        : requestedRatio <= 0.80
        ? ModelFitTier.tight
        : ModelFitTier.unsupported;
    if (tier == ModelFitTier.unsupported) {
      issues.add(ModelFitIssue.insufficientMemory);
    }
    if (issues.any(_isPermanentIssue)) tier = ModelFitTier.unsupported;

    final effectiveContext = tier == ModelFitTier.tight && context > 2048
        ? 2048
        : context;
    final requiredMemory = _requiredMemory(artifact, effectiveContext);
    if (hardware.memory.lowMemory ||
        hardware.memory.availableBytes < requiredMemory) {
      issues.add(ModelFitIssue.memoryPressure);
    }
    if (_hasThermalPressure(hardware.thermalStatus)) {
      issues.add(ModelFitIssue.thermalPressure);
    }

    return ModelFitResult(
      tier: tier,
      issues: Set.unmodifiable(issues),
      requiredMemoryBytes: requiredMemory,
      requiredStorageBytes: requiredStorage,
      requestedMemoryRatio: requestedRatio,
      effectiveContextTokens: effectiveContext,
      unloadBeforeActuate:
          tier == ModelFitTier.tight ||
          hardware.memory.totalBytes <= 6 * 1024 * 1024 * 1024,
    );
  }

  int _requiredMemory(ModelArtifact artifact, int contextTokens) =>
      artifact.fileSizeBytes +
      artifact.kvCacheBytesPerToken * contextTokens +
      computeOverheadBytes;
}

bool _isPermanentIssue(ModelFitIssue issue) => switch (issue) {
  ModelFitIssue.arm64Required ||
  ModelFitIssue.insufficientStorage ||
  ModelFitIssue.insufficientMemory ||
  ModelFitIssue.runtimeUnavailable => true,
  ModelFitIssue.memoryPressure || ModelFitIssue.thermalPressure => false,
};

bool _hasThermalPressure(ThermalStatus status) => switch (status) {
  ThermalStatus.unavailable ||
  ThermalStatus.none ||
  ThermalStatus.light => false,
  ThermalStatus.moderate ||
  ThermalStatus.severe ||
  ThermalStatus.critical ||
  ThermalStatus.emergency ||
  ThermalStatus.shutdown ||
  ThermalStatus.unknown => true,
};

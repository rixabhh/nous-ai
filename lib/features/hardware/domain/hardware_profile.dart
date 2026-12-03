enum ThermalStatus {
  unavailable,
  none,
  light,
  moderate,
  severe,
  critical,
  emergency,
  shutdown,
  unknown,
}

enum VulkanTier { unavailable, below12, version12OrNewer }

class MemoryProfile {
  const MemoryProfile({
    required this.totalBytes,
    required this.availableBytes,
    required this.lowMemoryThresholdBytes,
    required this.lowMemory,
    required this.lowRamDevice,
  });

  final int totalBytes;
  final int availableBytes;
  final int lowMemoryThresholdBytes;
  final bool lowMemory;
  final bool lowRamDevice;
}

class StorageProfile {
  const StorageProfile({
    required this.totalBytes,
    required this.availableBytes,
  });

  final int totalBytes;
  final int availableBytes;
}

class CpuCoreProfile {
  const CpuCoreProfile({required this.id, this.maxFrequencyKhz});

  final int id;
  final int? maxFrequencyKhz;
}

class CpuProfile {
  CpuProfile({
    required this.logicalCoreCount,
    required List<CpuCoreProfile> cores,
    required Set<String> features,
  }) : cores = List.unmodifiable(cores),
       features = Set.unmodifiable(features);

  final int logicalCoreCount;
  final List<CpuCoreProfile> cores;
  final Set<String> features;

  /// Counts measured cores above the lowest maximum-frequency cluster.
  int? get performanceCoreCount {
    final measuredFrequencies = cores
        .map((core) => core.maxFrequencyKhz)
        .whereType<int>()
        .where((frequency) => frequency > 0)
        .toList();
    if (measuredFrequencies.length != cores.length) return null;

    final frequencies = measuredFrequencies.toSet().toList()..sort();
    if (frequencies.length < 2) return null;

    final threshold = frequencies[1];
    return cores.where((core) => core.maxFrequencyKhz! >= threshold).length;
  }
}

class VulkanProfile {
  const VulkanProfile({
    required this.supported,
    this.apiVersion,
    this.hardwareLevel,
  });

  final bool supported;
  final int? apiVersion;
  final int? hardwareLevel;

  int? get major => apiVersion == null ? null : apiVersion! >> 22;
  int? get minor => apiVersion == null ? null : (apiVersion! >> 12) & 0x3ff;
  int? get patch => apiVersion == null ? null : apiVersion! & 0xfff;

  VulkanTier get tier {
    if (!supported || apiVersion == null) return VulkanTier.unavailable;
    return major! > 1 || (major == 1 && minor! >= 2)
        ? VulkanTier.version12OrNewer
        : VulkanTier.below12;
  }
}

class HardwareProfile {
  HardwareProfile({
    required this.capturedAt,
    required this.androidSdkInt,
    required this.manufacturer,
    required this.model,
    required this.socModel,
    required List<String> supportedAbis,
    required this.memory,
    required this.storage,
    required this.cpu,
    required this.vulkan,
    required this.thermalStatus,
  }) : supportedAbis = List.unmodifiable(supportedAbis);

  final DateTime capturedAt;
  final int androidSdkInt;
  final String manufacturer;
  final String model;
  final String? socModel;
  final List<String> supportedAbis;
  final MemoryProfile memory;
  final StorageProfile storage;
  final CpuProfile cpu;
  final VulkanProfile vulkan;
  final ThermalStatus thermalStatus;

  factory HardwareProfile.fromMap(Map<Object?, Object?> raw) {
    final memory = _map(raw, 'memory');
    final storage = _map(raw, 'storage');
    final cpu = _map(raw, 'cpu');
    final vulkan = _map(raw, 'vulkan');
    final cores = _list(cpu, 'cores').map((value) {
      final core = _castMap(value, 'cpu.cores');
      return CpuCoreProfile(
        id: _nonNegativeInt(core, 'id'),
        maxFrequencyKhz: _optionalPositiveInt(core, 'maxFrequencyKhz'),
      );
    }).toList();
    final logicalCoreCount = _positiveInt(cpu, 'logicalCoreCount');
    if (cores.length != logicalCoreCount ||
        cores.map((core) => core.id).toSet().length != cores.length) {
      throw const FormatException('CPU core topology is inconsistent');
    }

    final totalRam = _positiveInt(memory, 'totalBytes');
    final availableRam = _nonNegativeInt(memory, 'availableBytes');
    final totalStorage = _positiveInt(storage, 'totalBytes');
    final availableStorage = _nonNegativeInt(storage, 'availableBytes');
    final lowMemoryThreshold = _nonNegativeInt(
      memory,
      'lowMemoryThresholdBytes',
    );
    if (availableRam > totalRam || availableStorage > totalStorage) {
      throw const FormatException('Available capacity exceeds total capacity');
    }
    if (lowMemoryThreshold > totalRam) {
      throw const FormatException('Low-memory threshold exceeds total memory');
    }
    final supportedAbis = _list(
      raw,
      'supportedAbis',
    ).map((value) => _valueString(value, 'supportedAbis')).toSet().toList();
    if (supportedAbis.isEmpty) {
      throw const FormatException('At least one supported ABI is required');
    }

    return HardwareProfile(
      capturedAt: DateTime.fromMillisecondsSinceEpoch(
        _positiveInt(raw, 'capturedAtEpochMs'),
        isUtc: true,
      ),
      androidSdkInt: _positiveInt(raw, 'androidSdkInt'),
      manufacturer: _string(raw, 'manufacturer'),
      model: _string(raw, 'model'),
      socModel: _optionalString(raw, 'socModel'),
      supportedAbis: supportedAbis,
      memory: MemoryProfile(
        totalBytes: totalRam,
        availableBytes: availableRam,
        lowMemoryThresholdBytes: lowMemoryThreshold,
        lowMemory: _bool(memory, 'lowMemory'),
        lowRamDevice: _bool(memory, 'lowRamDevice'),
      ),
      storage: StorageProfile(
        totalBytes: totalStorage,
        availableBytes: availableStorage,
      ),
      cpu: CpuProfile(
        logicalCoreCount: logicalCoreCount,
        cores: cores,
        features: _list(cpu, 'features')
            .map((value) => _valueString(value, 'cpu.features').toLowerCase())
            .toSet(),
      ),
      vulkan: VulkanProfile(
        supported: _bool(vulkan, 'supported'),
        apiVersion: _optionalPositiveInt(vulkan, 'apiVersion'),
        hardwareLevel: _optionalNonNegativeInt(vulkan, 'hardwareLevel'),
      ),
      thermalStatus: ThermalStatus.values.firstWhere(
        (status) => status.name == _string(raw, 'thermalStatus'),
        orElse: () => ThermalStatus.unknown,
      ),
    );
  }
}

Map<Object?, Object?> _map(Map<Object?, Object?> source, String key) =>
    _castMap(source[key], key);

Map<Object?, Object?> _castMap(Object? value, String key) {
  if (value is Map<Object?, Object?>) return value;
  throw FormatException('$key must be a map');
}

List<Object?> _list(Map<Object?, Object?> source, String key) {
  final value = source[key];
  if (value is List<Object?>) return value;
  throw FormatException('$key must be a list');
}

int _positiveInt(Map<Object?, Object?> source, String key) {
  final value = source[key];
  if (value is int && value > 0) return value;
  throw FormatException('$key must be a positive integer');
}

int _nonNegativeInt(Map<Object?, Object?> source, String key) {
  final value = source[key];
  if (value is int && value >= 0) return value;
  throw FormatException('$key must be a non-negative integer');
}

int? _optionalPositiveInt(Map<Object?, Object?> source, String key) {
  if (source[key] == null) return null;
  return _positiveInt(source, key);
}

int? _optionalNonNegativeInt(Map<Object?, Object?> source, String key) {
  if (source[key] == null) return null;
  return _nonNegativeInt(source, key);
}

bool _bool(Map<Object?, Object?> source, String key) {
  final value = source[key];
  if (value is bool) return value;
  throw FormatException('$key must be a boolean');
}

String _string(Map<Object?, Object?> source, String key) =>
    _valueString(source[key], key);

String _valueString(Object? value, String key) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  throw FormatException('$key must be a non-empty string');
}

String? _optionalString(Map<Object?, Object?> source, String key) {
  if (source[key] == null) return null;
  return _string(source, key);
}

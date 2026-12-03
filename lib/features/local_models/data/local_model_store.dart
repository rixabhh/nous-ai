import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:nous/core/services/notification_service.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/features/hardware/application/hardware_profile_provider.dart';
import 'package:nous/features/local_models/data/gguf_inspector.dart';
import 'package:nous/features/local_models/data/local_model_engine.dart';
import 'package:nous/features/local_models/data/local_model_info.dart';
import 'package:nous/features/local_models/domain/gguf_metadata.dart';
import 'package:nous/features/local_models/domain/local_inference_safety.dart';
import 'package:nous/features/local_models/domain/model_fit.dart';
import 'package:nous/features/local_models/domain/model_catalog.dart';
import 'package:uuid/uuid.dart';

class LocalModelState {
  const LocalModelState({
    this.models = const [],
    this.activeModelId,
    this.isLoadingModel = false,
    this.loadingModelId,
    this.downloadProgress = const {},
    this.downloadingModelId,
    this.downloadStatus = const {},
    this.totalDeviceRamGb,
    this.errorMessage,
  });

  final List<LocalModelInfo> models;
  final String? activeModelId;
  final bool isLoadingModel;
  final String? loadingModelId;
  final Map<String, double> downloadProgress;
  final String? downloadingModelId;
  final Map<String, String> downloadStatus;
  final double? totalDeviceRamGb;
  final String? errorMessage;

  bool isDownloading(String modelId) => downloadingModelId == modelId;
  double getProgress(String modelId) => downloadProgress[modelId] ?? 0.0;
  String? getStatus(String modelId) => downloadStatus[modelId];

  LocalModelInfo? get activeModel {
    if (activeModelId == null) {
      return models.where((m) => m.isLoadedInRam).firstOrNull ??
          models.where((m) => m.isDownloaded).firstOrNull ??
          models.firstOrNull;
    }
    return models.where((m) => m.id == activeModelId).firstOrNull;
  }

  double get totalAllocatedRamMb {
    var total = 0.0;
    for (final m in models) {
      if (m.isLoadedInRam) total += m.ramUsageMb;
    }
    return total;
  }

  LocalModelState copyWith({
    List<LocalModelInfo>? models,
    String? activeModelId,
    bool? isLoadingModel,
    String? loadingModelId,
    Map<String, double>? downloadProgress,
    String? downloadingModelId,
    Map<String, String>? downloadStatus,
    double? totalDeviceRamGb,
    String? errorMessage,
    bool clearActiveModel = false,
    bool clearLoadingModelId = false,
    bool clearDownloadingId = false,
    bool clearError = false,
  }) => LocalModelState(
    models: models ?? this.models,
    activeModelId: clearActiveModel
        ? null
        : (activeModelId ?? this.activeModelId),
    isLoadingModel: isLoadingModel ?? this.isLoadingModel,
    loadingModelId: clearLoadingModelId
        ? null
        : (loadingModelId ?? this.loadingModelId),
    downloadProgress: downloadProgress ?? this.downloadProgress,
    downloadingModelId: clearDownloadingId
        ? null
        : (downloadingModelId ?? this.downloadingModelId),
    downloadStatus: downloadStatus ?? this.downloadStatus,
    totalDeviceRamGb: totalDeviceRamGb ?? this.totalDeviceRamGb,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

final localModelStoreProvider =
    NotifierProvider<LocalModelStoreNotifier, LocalModelState>(
      LocalModelStoreNotifier.new,
    );

class LocalModelStoreNotifier extends Notifier<LocalModelState> {
  static const _kLocalModelsKey = 'nous_local_models_json';
  static const _kActiveLocalModelIdKey = 'nous_active_local_model_id';
  static const _uuid = Uuid();
  final Map<String, CancelToken> _cancelTokens = {};
  final GgufInspector _ggufInspector = GgufInspector();
  static const _safetyPolicy = LocalInferenceSafetyPolicy();

  static List<LocalModelInfo> get defaultPresetModels => ModelCatalog.artifacts
      .where((artifact) => artifact.runtimeReady)
      .map(
        (artifact) => LocalModelInfo(
          id: artifact.id,
          name: artifact.fileName,
          filePath: '/storage/emulated/0/Download/${artifact.fileName}',
          fileSizeBytes: artifact.fileSizeBytes,
          type: LocalModelType.chatGguf,
          quantization: artifact.quantization,
          downloadUrl: artifact.downloadUrl,
          description: artifact.summary,
          architecture: artifact.architecture,
          promptFormat: artifact.promptFormat,
          ramUsageMb: artifact.fileSizeBytes / (1024 * 1024) * 1.5,
          contextSize: artifact.defaultContextTokens,
          isDefault: artifact.id == 'preset_smollm2_360m',
          importedAt: DateTime.now(),
        ),
      )
      .toList(growable: false);

  static List<LocalModelInfo> reconcilePresets(
    List<LocalModelInfo> savedModels,
  ) {
    final presets = {
      for (final preset in defaultPresetModels) preset.id: preset,
    };
    final reconciled = savedModels
        .where(
          (model) =>
              !model.id.startsWith('preset_') ||
              presets.containsKey(model.id) ||
              model.isDownloaded,
        )
        .map((model) {
          final preset = presets[model.id];
          if (preset == null) return model;
          return model.copyWith(
            name: preset.name,
            downloadUrl: preset.downloadUrl,
            fileSizeBytes: preset.fileSizeBytes,
            quantization: preset.quantization,
            description: preset.description,
            architecture: preset.architecture,
            promptFormat: preset.promptFormat,
            type: preset.type,
            contextSize: preset.contextSize,
          );
        })
        .toList();
    final existingIds = reconciled.map((model) => model.id).toSet();
    return [
      ...presets.values.where((preset) => !existingIds.contains(preset.id)),
      ...reconciled,
    ];
  }

  @override
  LocalModelState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawJson = prefs.getString(_kLocalModelsKey);
    final activeId = prefs.getString(_kActiveLocalModelIdKey);

    List<LocalModelInfo> models = [];
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final list = jsonDecode(rawJson) as List;
        models = list
            .map(
              (item) => LocalModelInfo.fromJson(
                item as Map<String, dynamic>,
              ).copyWith(isLoadedInRam: false),
            )
            .toList();
      } catch (_) {}
    }

    final reconciledModels = reconcilePresets(models);
    if (!_sameModelIds(models, reconciledModels)) {
      models = reconciledModels;
      _saveModels(models);
    }

    final validActiveId = models.any((model) => model.id == activeId)
        ? activeId
        : null;

    return LocalModelState(
      models: models,
      activeModelId:
          validActiveId ??
          models.where((m) => m.isLoadedInRam).firstOrNull?.id ??
          models.where((m) => m.isDownloaded).firstOrNull?.id ??
          models.firstOrNull?.id,
    );
  }

  Future<void> _saveModels(List<LocalModelInfo> models) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final rawJson = jsonEncode(models.map((m) => m.toJson()).toList());
    await prefs.setString(_kLocalModelsKey, rawJson);
  }

  /// Imports a local GGUF model after validating its real header.
  Future<LocalModelInfo?> importModelFromFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['gguf'],
      );

      if (files.isEmpty) return null;
      final file = files.first;
      final path = file.path;
      if (path == null) return null;

      final name = file.name;
      final inspection = await _ggufInspector.inspectLocal(path);
      final size = inspection.fileSizeBytes;
      final hardware = await ref.read(hardwareProfileProvider.future);
      final loadPlan = _safetyPolicy.evaluate(
        metadata: inspection.metadata,
        fileSizeBytes: size,
        modelName: name,
        requestedContextTokens: inspection.metadata.contextLength.clamp(
          1,
          4096,
        ),
        hardware: hardware,
      );
      final compatibilityProblem = _compatibilityProblem(loadPlan);
      if (compatibilityProblem != null) {
        state = state.copyWith(errorMessage: compatibilityProblem);
        return null;
      }

      final model = LocalModelInfo(
        id: _uuid.v4(),
        name: name,
        filePath: path,
        fileSizeBytes: size,
        type: LocalModelType.chatGguf,
        quantization: inspection.metadata.quantization,
        architecture: inspection.metadata.architecture,
        promptFormat: loadPlan.promptFormat,
        isLoadedInRam: false,
        ramUsageMb: (size / (1024 * 1024) * 1.15),
        contextSize: loadPlan.contextTokens,
        threads: loadPlan.threads,
        gpuLayers: 0,
        isDefault: state.models.isEmpty,
        importedAt: DateTime.now(),
      );

      final updated = [...state.models, model];
      state = state.copyWith(models: updated);
      await _saveModels(updated);
      return model;
    } on GgufFormatException {
      state = state.copyWith(
        errorMessage:
            'That file is not a supported GGUF model. Choose a complete GGUF v2 or v3 file.',
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        errorMessage:
            'Nous could not open that model file. Try choosing it again.',
      );
      return null;
    }
  }

  /// Downloads a GGUF model directly from HuggingFace to storage.
  Future<void> downloadModel(LocalModelInfo model) async {
    final url = model.downloadUrl;
    if (url == null || url.isEmpty) {
      state = state.copyWith(
        errorMessage: 'No direct download URL available for "${model.name}".',
      );
      return;
    }

    if (state.downloadingModelId == model.id) return;

    final cancelToken = CancelToken();
    _cancelTokens[model.id] = cancelToken;

    state = state.copyWith(
      downloadingModelId: model.id,
      downloadProgress: {...state.downloadProgress, model.id: 0.01},
      downloadStatus: {...state.downloadStatus, model.id: 'Connecting…'},
      clearError: true,
    );

    final notifService = ref.read(notificationServiceProvider);
    final notifId = model.name.hashCode.abs() % 100000;

    // Target storage directory (Android Downloads or App documents)
    String targetPath = '/storage/emulated/0/Download/${model.name}';
    bool canWriteExternal = false;
    try {
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (!downloadDir.existsSync()) {
        downloadDir.createSync(recursive: true);
      }
      final probe = File(
        '/storage/emulated/0/Download/.probe_${DateTime.now().millisecondsSinceEpoch}',
      );
      probe.writeAsStringSync('test');
      probe.deleteSync();
      canWriteExternal = true;
    } catch (_) {
      canWriteExternal = false;
    }

    if (!canWriteExternal) {
      final docDir = await getApplicationDocumentsDirectory();
      targetPath = '${docDir.path}/${model.name}';
    }
    targetPath = _availableModelPath(targetPath);

    final tempPath = '$targetPath.part';

    try {
      final remoteInspection = await _ggufInspector.inspectRemote(
        Uri.parse(url),
      );
      final hardware = await ref.read(hardwareProfileProvider.future);
      final downloadPlan = _safetyPolicy.evaluate(
        metadata: remoteInspection.metadata,
        fileSizeBytes: remoteInspection.fileSizeBytes,
        modelName: model.name,
        requestedContextTokens: model.contextSize,
        hardware: hardware,
        enforceStorageHeadroom: true,
      );
      final compatibilityProblem = _compatibilityProblem(downloadPlan);
      if (compatibilityProblem != null) {
        throw _LocalModelSafetyException(compatibilityProblem);
      }
      final dio = Dio(
        BaseOptions(
          followRedirects: true,
          maxRedirects: 10,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(minutes: 60),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Linux; Android 15; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Mobile Safari/537.36',
            'Accept': '*/*',
          },
        ),
      );
      int lastNotifUpdate = 0;

      await dio.download(
        url,
        tempPath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total <= 0) {
            total = remoteInspection.fileSizeBytes;
          }
          final progress = (received / total).clamp(0.0, 1.0);
          final recMb = (received / (1024 * 1024)).toStringAsFixed(1);
          final totMb = (total / (1024 * 1024)).toStringAsFixed(1);
          final statusStr =
              '${(progress * 100).toStringAsFixed(0)}% • $recMb MB / $totMb MB';

          state = state.copyWith(
            downloadProgress: {...state.downloadProgress, model.id: progress},
            downloadStatus: {...state.downloadStatus, model.id: statusStr},
          );

          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - lastNotifUpdate > 800 || progress >= 0.99) {
            lastNotifUpdate = now;
            notifService.showDownloadProgress(
              id: notifId,
              title: 'Nous: Downloading ${model.name}',
              body: statusStr,
              progress: (progress * 100).toInt(),
              maxProgress: 100,
              ongoing: true,
            );
          }
        },
      );

      final tempFile = File(tempPath);
      final localInspection = await _ggufInspector.inspectLocal(tempPath);
      if (localInspection.fileSizeBytes != remoteInspection.fileSizeBytes) {
        throw const GgufFormatException(
          'The downloaded GGUF size does not match its remote metadata.',
        );
      }
      final localPlan = _safetyPolicy.evaluate(
        metadata: localInspection.metadata,
        fileSizeBytes: localInspection.fileSizeBytes,
        modelName: model.name,
        requestedContextTokens: model.contextSize,
        hardware: hardware,
      );
      final localCompatibilityProblem = _compatibilityProblem(localPlan);
      if (localCompatibilityProblem != null) {
        throw _LocalModelSafetyException(localCompatibilityProblem);
      }
      tempFile.renameSync(targetPath);

      // Success notification
      await notifService.showNotification(
        id: notifId,
        title: '✅ Model Download Complete',
        body: '${model.name} saved to Downloads folder! Tap to load into RAM.',
      );

      final fileSize = localInspection.fileSizeBytes;

      final updated = state.models.map((m) {
        if (m.id == model.id) {
          return m.copyWith(
            filePath: targetPath,
            fileSizeBytes: fileSize > 0 ? fileSize : m.fileSizeBytes,
            quantization: localInspection.metadata.quantization,
            architecture: localInspection.metadata.architecture,
            promptFormat: localPlan.promptFormat,
            contextSize: localPlan.contextTokens,
            threads: localPlan.threads,
            gpuLayers: 0,
          );
        }
        return m;
      }).toList();

      state = state.copyWith(
        models: updated,
        clearDownloadingId: true,
        downloadProgress: {...state.downloadProgress, model.id: 1.0},
        downloadStatus: {...state.downloadStatus, model.id: 'Downloaded'},
      );

      await _saveModels(updated);
    } catch (error) {
      if (cancelToken.isCancelled) {
        state = state.copyWith(
          clearDownloadingId: true,
          downloadStatus: {...state.downloadStatus, model.id: 'Cancelled'},
        );
      } else {
        state = state.copyWith(
          clearDownloadingId: true,
          errorMessage: error is _LocalModelSafetyException
              ? error.message
              : error is GgufFormatException
              ? 'This download is not a complete, supported GGUF model.'
              : 'The model could not be downloaded. Check the connection and try again.',
          downloadStatus: {...state.downloadStatus, model.id: 'Failed'},
        );
      }
      try {
        final tempFile = File(tempPath);
        if (tempFile.existsSync()) tempFile.deleteSync();
      } catch (_) {}
      await notifService.cancelNotification(notifId);
    } finally {
      _cancelTokens.remove(model.id);
    }
  }

  /// Cancels an in-progress model download.
  void cancelDownload(String modelId) {
    final token = _cancelTokens[modelId];
    if (token != null && !token.isCancelled) {
      token.cancel();
    }
  }

  /// Loads the selected model into RAM memory.
  Future<void> loadModelIntoRam(String modelId) async {
    if (state.isLoadingModel) return;
    state = state.copyWith(
      isLoadingModel: true,
      loadingModelId: modelId,
      clearError: true,
    );

    final targetModel = state.models.where((m) => m.id == modelId).firstOrNull;
    if (targetModel == null) {
      state = state.copyWith(
        isLoadingModel: false,
        clearLoadingModelId: true,
        errorMessage: 'Model configuration not found.',
      );
      return;
    }

    try {
      final effectivePath = targetModel.effectiveFilePath;
      LocalModelInfo? validatedModel;
      final isImageFile =
          targetModel.type == LocalModelType.imageModel ||
          effectivePath.toLowerCase().endsWith('.safetensors') ||
          effectivePath.toLowerCase().endsWith('.ckpt') ||
          effectivePath.toLowerCase().endsWith('.pt') ||
          effectivePath.toLowerCase().endsWith('.bin') ||
          effectivePath.toLowerCase().contains('realistic') ||
          effectivePath.toLowerCase().contains('diffusion');

      if (!isImageFile &&
          (targetModel.type == LocalModelType.chatGguf ||
              targetModel.type == LocalModelType.uncensoredGguf)) {
        final file = File(effectivePath);
        if (!file.existsSync()) {
          state = state.copyWith(
            isLoadingModel: false,
            clearLoadingModelId: true,
            errorMessage:
                'The model file is missing. Download it again or choose another model.',
          );
          return;
        }

        try {
          final inspection = await _ggufInspector.inspectLocal(effectivePath);
          final hardware = await ref.read(hardwareProfileProvider.future);
          final loadPlan = _safetyPolicy.evaluate(
            metadata: inspection.metadata,
            fileSizeBytes: inspection.fileSizeBytes,
            modelName: targetModel.name,
            requestedContextTokens: targetModel.contextSize,
            hardware: hardware,
            enforceStorageHeadroom: false,
          );
          final loadProblem = _loadProblem(loadPlan);
          if (loadProblem != null) {
            state = state.copyWith(
              isLoadingModel: false,
              clearLoadingModelId: true,
              errorMessage: loadProblem,
            );
            return;
          }
          final safeModel = targetModel.copyWith(
            filePath: effectivePath,
            fileSizeBytes: inspection.fileSizeBytes,
            quantization: inspection.metadata.quantization,
            architecture: inspection.metadata.architecture,
            promptFormat: loadPlan.promptFormat,
            contextSize: loadPlan.contextTokens,
            threads: loadPlan.threads,
            gpuLayers: 0,
          );
          validatedModel = safeModel;
          final success = await ref
              .read(localInferenceEngineProvider)
              .loadModel(safeModel);
          if (!success) {
            final unloadedModels = state.models
                .map(
                  (model) => model.isLoadedInRam
                      ? model.copyWith(isLoadedInRam: false)
                      : model,
                )
                .toList();
            state = state.copyWith(
              models: unloadedModels,
              isLoadingModel: false,
              clearLoadingModelId: true,
              errorMessage:
                  'The compatible model still could not start. Download it again or try a smaller model.',
            );
            await _saveModels(unloadedModels);
            return;
          }
        } on GgufFormatException {
          state = state.copyWith(
            isLoadingModel: false,
            clearLoadingModelId: true,
            errorMessage:
                'This file is not a complete, supported GGUF model. Download it again or choose another model.',
          );
          return;
        }
      } else {
        state = state.copyWith(
          isLoadingModel: false,
          clearLoadingModelId: true,
          errorMessage:
              'On-device image model execution is not available in this build.',
        );
        return;
      }

      final updated = state.models.map((m) {
        if (m.id == modelId) {
          final source = validatedModel ?? m;
          var realSize = m.fileSizeBytes;
          try {
            final f = File(effectivePath);
            if (f.existsSync()) realSize = f.lengthSync();
          } catch (_) {}
          final ramUsage = realSize > 0
              ? (realSize / (1024 * 1024) * 1.15)
              : m.ramUsageMb;
          return source.copyWith(
            filePath: effectivePath,
            type: isImageFile ? LocalModelType.imageModel : m.type,
            isLoadedInRam: true,
            ramUsageMb: ramUsage > 0 ? ramUsage : m.ramUsageMb,
            fileSizeBytes: realSize > 0 ? realSize : m.fileSizeBytes,
          );
        }
        return m.isLoadedInRam ? m.copyWith(isLoadedInRam: false) : m;
      }).toList();

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(_kActiveLocalModelIdKey, modelId);

      state = state.copyWith(
        models: updated,
        activeModelId: modelId,
        isLoadingModel: false,
        clearLoadingModelId: true,
      );
      await _saveModels(updated);
    } catch (_) {
      state = state.copyWith(
        isLoadingModel: false,
        clearLoadingModelId: true,
        errorMessage:
            'The model could not be loaded. Try a smaller compatible model or download it again.',
      );
    }
  }

  /// Unloads the model from RAM memory.
  Future<void> unloadModelFromRam(String modelId) async {
    try {
      await ref.read(localInferenceEngineProvider).unload();
    } catch (_) {}

    final updated = state.models.map((m) {
      if (m.id == modelId) {
        return m.copyWith(isLoadedInRam: false);
      }
      return m;
    }).toList();

    state = state.copyWith(models: updated);
    await _saveModels(updated);
  }

  /// Deletes an imported model from the list.
  Future<void> deleteModel(String modelId) async {
    if (state.activeModelId == modelId) {
      try {
        await ref.read(localInferenceEngineProvider).unload();
      } catch (_) {}
    }

    final updated = state.models.where((m) => m.id != modelId).toList();
    final newActiveId = state.activeModelId == modelId
        ? (updated.firstOrNull?.id)
        : state.activeModelId;

    state = state.copyWith(
      models: updated,
      activeModelId: newActiveId,
      clearActiveModel: newActiveId == null,
    );
    await _saveModels(updated);
  }

  /// Updates parameters for a model (Context size, CPU threads, GPU layers).
  Future<void> updateModelConfig(
    String modelId, {
    int? contextSize,
    int? threads,
    int? gpuLayers,
  }) async {
    final updated = state.models.map((m) {
      if (m.id == modelId) {
        return m.copyWith(
          contextSize: contextSize ?? m.contextSize,
          threads: threads ?? m.threads,
          gpuLayers: gpuLayers ?? m.gpuLayers,
        );
      }
      return m;
    }).toList();

    state = state.copyWith(models: updated);
    await _saveModels(updated);
  }

  /// Sets model type (Chat LLM vs Local Image Model).
  Future<void> setModelType(String modelId, LocalModelType type) async {
    final updated = state.models.map((m) {
      if (m.id == modelId) {
        return m.copyWith(type: type);
      }
      return m;
    }).toList();

    state = state.copyWith(models: updated);
    await _saveModels(updated);
  }

  /// Switches to image generation mode.
  Future<void> switchToImageMode() async {
    final existingImageModel = state.models
        .where((m) => m.type == LocalModelType.imageModel)
        .firstOrNull;
    if (existingImageModel != null) {
      setActiveModel(existingImageModel.id);
    } else if (state.activeModel != null) {
      await setModelType(state.activeModel!.id, LocalModelType.imageModel);
    }
  }

  /// Switches to chat LLM mode.
  Future<void> switchToChatMode() async {
    final existingChatModel = state.models
        .where((m) => m.type == LocalModelType.chatGguf)
        .firstOrNull;
    if (existingChatModel != null) {
      setActiveModel(existingChatModel.id);
    } else if (state.activeModel != null) {
      await setModelType(state.activeModel!.id, LocalModelType.chatGguf);
    }
  }

  /// Updates image generation parameters for the active or preset model.
  Future<void> updateActiveOrPresetImageParams({
    int? steps,
    double? cfgScale,
    String? aspectRatio,
    String? sampler,
    String? negativePrompt,
  }) async {
    final active = state.activeModel;
    if (active != null) {
      await updateImageParams(
        active.id,
        steps: steps,
        cfgScale: cfgScale,
        aspectRatio: aspectRatio,
        sampler: sampler,
        negativePrompt: negativePrompt,
      );
    } else if (state.models.isNotEmpty) {
      await updateImageParams(
        state.models.first.id,
        steps: steps,
        cfgScale: cfgScale,
        aspectRatio: aspectRatio,
        sampler: sampler,
        negativePrompt: negativePrompt,
      );
    }
  }

  /// Updates image generation parameters for an image model.
  Future<void> updateImageParams(
    String modelId, {
    int? steps,
    double? cfgScale,
    String? aspectRatio,
    String? sampler,
    String? negativePrompt,
  }) async {
    final updated = state.models.map((m) {
      if (m.id == modelId) {
        return m.copyWith(
          steps: steps ?? m.steps,
          cfgScale: cfgScale ?? m.cfgScale,
          aspectRatio: aspectRatio ?? m.aspectRatio,
          sampler: sampler ?? m.sampler,
          negativePrompt: negativePrompt ?? m.negativePrompt,
        );
      }
      return m;
    }).toList();

    state = state.copyWith(models: updated);
    await _saveModels(updated);
  }

  void setActiveModel(String modelId) {
    state = state.copyWith(activeModelId: modelId);
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_kActiveLocalModelIdKey, modelId);
  }
}

bool _sameModelIds(List<LocalModelInfo> left, List<LocalModelInfo> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index].id != right[index].id) return false;
  }
  return true;
}

String _availableModelPath(String preferredPath) {
  if (!File(preferredPath).existsSync()) return preferredPath;
  final separatorIndex = preferredPath.lastIndexOf(Platform.pathSeparator);
  final extensionIndex = preferredPath.lastIndexOf('.');
  final hasExtension = extensionIndex > separatorIndex;
  final stem = hasExtension
      ? preferredPath.substring(0, extensionIndex)
      : preferredPath;
  final extension = hasExtension ? preferredPath.substring(extensionIndex) : '';
  for (var suffix = 2; suffix < 1000; suffix++) {
    final candidate = '$stem ($suffix)$extension';
    if (!File(candidate).existsSync()) return candidate;
  }
  return '$stem-${DateTime.now().millisecondsSinceEpoch}$extension';
}

String? _compatibilityProblem(LocalLoadPlan plan) {
  if (plan.runtimeBlockers.contains(
    LocalRuntimeBlocker.functionGemmaTemplate,
  )) {
    return 'FunctionGemma needs a stricter tool-call format that this build does not enable yet.';
  }
  if (plan.runtimeBlockers.isNotEmpty) {
    return 'This model type or quantization is not supported safely in this build.';
  }
  if (plan.fit.issues.contains(ModelFitIssue.arm64Required)) {
    return 'On-device models require an ARM64 Android device.';
  }
  if (plan.fit.issues.contains(ModelFitIssue.insufficientStorage)) {
    return 'There is not enough free space for this model and its safe download headroom.';
  }
  if (plan.fit.issues.contains(ModelFitIssue.insufficientMemory)) {
    return 'This model needs more memory than this device can safely provide.';
  }
  return null;
}

String? _loadProblem(LocalLoadPlan plan) {
  final compatibilityProblem = _compatibilityProblem(plan);
  if (compatibilityProblem != null) return compatibilityProblem;
  if (plan.fit.issues.contains(ModelFitIssue.thermalPressure)) {
    return 'The device is too warm to load a local model safely. Let it cool, then try again.';
  }
  if (plan.fit.issues.contains(ModelFitIssue.memoryPressure)) {
    return 'The device is low on available memory. Close other apps, then try again.';
  }
  return null;
}

class _LocalModelSafetyException implements Exception {
  const _LocalModelSafetyException(this.message);

  final String message;
}

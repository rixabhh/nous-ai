import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../hardware/application/hardware_profile_provider.dart';
import '../../hardware/domain/hardware_profile.dart';
import '../../local_models/data/local_model_info.dart';
import '../../local_models/data/local_model_store.dart';
import '../../local_models/domain/model_catalog.dart';
import '../../local_models/domain/model_fit.dart';

enum _ModelFilter { all, chat, image }

class LocalModelsScreen extends ConsumerStatefulWidget {
  const LocalModelsScreen({super.key});

  @override
  ConsumerState<LocalModelsScreen> createState() => _LocalModelsScreenState();
}

class _LocalModelsScreenState extends ConsumerState<LocalModelsScreen> {
  _ModelFilter _filter = _ModelFilter.all;

  Future<void> _import() async {
    final model = await ref
        .read(localModelStoreProvider.notifier)
        .importModelFromFile();
    if (model != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${model.name} was added to Nous.')),
      );
    }
  }

  Future<void> _remove(LocalModelInfo model) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this model?'),
        content: const Text(
          'The model will be removed from Nous. The original file is not deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep model'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(localModelStoreProvider.notifier).deleteModel(model.id);
    }
  }

  Future<void> _showSettings(LocalModelInfo model) async {
    var type = model.type;
    var contextSize = model.contextSize;
    var threads = model.threads;
    var gpuLayers = model.gpuLayers;
    var steps = model.steps;
    var guidance = model.cfgScale;
    var sampler = model.sampler;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => FractionallySizedBox(
          heightFactor: 0.86,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Model settings',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AstryxTokens.space4),
                Expanded(
                  child: ListView(
                    children: [
                      SegmentedButton<LocalModelType>(
                        showSelectedIcon: false,
                        expandedInsets: EdgeInsets.zero,
                        segments: const [
                          ButtonSegment(
                            value: LocalModelType.chatGguf,
                            label: Text('Chat'),
                          ),
                          ButtonSegment(
                            value: LocalModelType.imageModel,
                            label: Text('Image'),
                          ),
                        ],
                        selected: {
                          type == LocalModelType.imageModel
                              ? LocalModelType.imageModel
                              : LocalModelType.chatGguf,
                        },
                        onSelectionChanged: (selection) =>
                            setSheetState(() => type = selection.first),
                      ),
                      const SizedBox(height: AstryxTokens.space6),
                      if (type == LocalModelType.imageModel) ...[
                        Text(
                          'On-device image execution is not available in this build. These settings are retained for a future compatible runtime.',
                          style: TextStyle(color: context.astryx.textSecondary),
                        ),
                        const SizedBox(height: AstryxTokens.space6),
                        _SheetSlider(
                          title: 'Steps',
                          value: steps.toDouble(),
                          valueLabel: '$steps',
                          min: 1,
                          max: 50,
                          divisions: 49,
                          onChanged: (value) =>
                              setSheetState(() => steps = value.toInt()),
                        ),
                        _SheetSlider(
                          title: 'Guidance',
                          value: guidance,
                          valueLabel: guidance.toStringAsFixed(1),
                          min: 1,
                          max: 20,
                          divisions: 38,
                          onChanged: (value) =>
                              setSheetState(() => guidance = value),
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: sampler,
                          decoration: const InputDecoration(
                            labelText: 'Sampler',
                          ),
                          items: const ['Euler A', 'Euler', 'DPM++ 2M Karras']
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setSheetState(() => sampler = value);
                            }
                          },
                        ),
                      ] else ...[
                        DropdownButtonFormField<int>(
                          initialValue: contextSize,
                          decoration: const InputDecoration(
                            labelText: 'Context size',
                          ),
                          items: {1024, 2048, 4096, 8192, contextSize}
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text('$value tokens'),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setSheetState(() => contextSize = value);
                            }
                          },
                        ),
                        const SizedBox(height: AstryxTokens.space6),
                        _SheetSlider(
                          title: 'CPU threads',
                          value: threads.toDouble(),
                          valueLabel: '$threads',
                          min: 1,
                          max: 12,
                          divisions: 11,
                          onChanged: (value) =>
                              setSheetState(() => threads = value.toInt()),
                        ),
                        _SheetSlider(
                          title: 'GPU layers',
                          value: gpuLayers.toDouble().clamp(0, 64),
                          valueLabel: '$gpuLayers',
                          min: 0,
                          max: 64,
                          divisions: 64,
                          onChanged: (value) =>
                              setSheetState(() => gpuLayers = value.toInt()),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AstryxTokens.space4),
                AppButton(
                  label: 'Save model settings',
                  expanded: true,
                  onPressed: () async {
                    final notifier = ref.read(localModelStoreProvider.notifier);
                    await notifier.setModelType(model.id, type);
                    await notifier.updateModelConfig(
                      model.id,
                      contextSize: contextSize,
                      threads: threads,
                      gpuLayers: gpuLayers,
                    );
                    await notifier.updateImageParams(
                      model.id,
                      steps: steps,
                      cfgScale: guidance,
                      sampler: sampler,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(localModelStoreProvider);
    final hardware = ref.watch(hardwareProfileProvider);
    final notifier = ref.read(localModelStoreProvider.notifier);
    final filteredModels = state.models
        .where(
          (model) => switch (_filter) {
            _ModelFilter.all => true,
            _ModelFilter.chat => model.type != LocalModelType.imageModel,
            _ModelFilter.image => model.type == LocalModelType.imageModel,
          },
        )
        .toList();
    final addedModels = filteredModels
        .where((model) => model.isDownloaded || !model.id.startsWith('preset_'))
        .toList();
    final compatiblePresetIds = hardware.valueOrNull == null
        ? const <String>{}
        : ModelCatalog.discoverable(
            hardware.valueOrNull!,
          ).map((artifact) => artifact.id).toSet();
    final optionalModels = filteredModels
        .where(
          (model) =>
              !model.isDownloaded &&
              model.id.startsWith('preset_') &&
              compatiblePresetIds.contains(model.id),
        )
        .toList();

    return AppSettingsPage(
      title: 'Run on this device',
      description:
          'Add compatible model files for private, offline work. Large models may exceed your device memory.',
      actions: [
        IconButton(
          tooltip: 'Add model file',
          onPressed: _import,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      children: [
        AppSection(
          title: 'Device status',
          child: switch (hardware) {
            AsyncData(:final value) => _HardwareSummary(
              profile: value,
              loadedRamMb: state.totalAllocatedRamMb,
              onRefresh: () => ref.invalidate(hardwareProfileProvider),
            ),
            AsyncError() => AppSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StatusPill(
                    label: 'Device check unavailable',
                    status: AppStatus.warning,
                  ),
                  const SizedBox(height: AstryxTokens.space3),
                  Text(
                    'Nous will not recommend or load an unverified model. Refresh the check before choosing a download.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.astryx.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AstryxTokens.space4),
                  AppButton(
                    label: 'Refresh device check',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => ref.invalidate(hardwareProfileProvider),
                  ),
                ],
              ),
            ),
            _ => const AppSurface(
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: AstryxTokens.space3),
                  Expanded(child: Text('Checking this device…')),
                ],
              ),
            ),
          },
        ),
        if (state.errorMessage != null) ...[
          const SizedBox(height: AstryxTokens.space4),
          AppSurface(
            color: context.astryx.errorMuted,
            child: Text(
              state.errorMessage!.contains('image model execution')
                  ? 'On-device image model execution is not available in this build.'
                  : 'The model action could not be completed. Check the file and available device memory.',
              style: TextStyle(color: context.astryx.textError),
            ),
          ),
        ],
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Models',
          trailing: AppButton(
            label: 'Add file',
            icon: Icons.upload_file_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: _import,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_ModelFilter>(
                showSelectedIcon: false,
                expandedInsets: EdgeInsets.zero,
                segments: const [
                  ButtonSegment(value: _ModelFilter.all, label: Text('All')),
                  ButtonSegment(value: _ModelFilter.chat, label: Text('Chat')),
                  ButtonSegment(
                    value: _ModelFilter.image,
                    label: Text('Image'),
                  ),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) =>
                    setState(() => _filter = selection.first),
              ),
              const SizedBox(height: AstryxTokens.space4),
              if (addedModels.isEmpty)
                AppSurface(
                  child: Text(
                    'No model files in this category. Add a file from your device or browse the optional downloads below.',
                    style: TextStyle(color: context.astryx.textSecondary),
                  ),
                )
              else
                for (final model in addedModels) ...[
                  _ModelCard(
                    model: model,
                    state: state,
                    active: state.activeModelId == model.id,
                    onDownload: () => notifier.downloadModel(model),
                    onCancelDownload: () => notifier.cancelDownload(model.id),
                    onLoad: () => notifier.loadModelIntoRam(model.id),
                    onUnload: () => notifier.unloadModelFromRam(model.id),
                    onSettings: () => _showSettings(model),
                    onRemove: model.id.startsWith('preset_')
                        ? null
                        : () => _remove(model),
                  ),
                  const SizedBox(height: AstryxTokens.space3),
                ],
              if (optionalModels.isNotEmpty) ...[
                const SizedBox(height: AstryxTokens.space4),
                AppSurface(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    title: const Text('Browse optional downloads'),
                    subtitle: Text(
                      '${optionalModels.length} compatible model${optionalModels.length == 1 ? '' : 's'}',
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    children: [
                      for (final model in optionalModels) ...[
                        _ModelCard(
                          model: model,
                          state: state,
                          active: state.activeModelId == model.id,
                          onDownload: () => notifier.downloadModel(model),
                          onCancelDownload: () =>
                              notifier.cancelDownload(model.id),
                          onLoad: () => notifier.loadModelIntoRam(model.id),
                          onUnload: () => notifier.unloadModelFromRam(model.id),
                          onSettings: () => _showSettings(model),
                        ),
                        const SizedBox(height: AstryxTokens.space3),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HardwareSummary extends StatelessWidget {
  const _HardwareSummary({
    required this.profile,
    required this.loadedRamMb,
    required this.onRefresh,
  });

  final HardwareProfile profile;
  final double loadedRamMb;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    const policy = ModelFitPolicy();
    final compatible = ModelCatalog.artifacts
        .map(
          (artifact) =>
              (artifact: artifact, fit: policy.evaluate(artifact, profile)),
        )
        .where((entry) => entry.fit.isDeviceCompatible)
        .toList();
    final ready = compatible.where((entry) => entry.fit.canLoadNow).toList();
    final recommendation =
        ready
            .where(
              (entry) => entry.artifact.roles.contains(ModelRole.assistant),
            )
            .firstOrNull ??
        ready.firstOrNull;
    final thermalPressure = switch (profile.thermalStatus) {
      ThermalStatus.moderate ||
      ThermalStatus.severe ||
      ThermalStatus.critical ||
      ThermalStatus.emergency ||
      ThermalStatus.shutdown ||
      ThermalStatus.unknown => true,
      _ => false,
    };
    final (statusLabel, status) = compatible.isEmpty
        ? ('No safe model match', AppStatus.error)
        : thermalPressure
        ? ('Let device cool', AppStatus.warning)
        : profile.memory.lowMemory || recommendation == null
        ? ('Close other apps first', AppStatus.warning)
        : ('Ready for local AI', AppStatus.success);
    final deviceName = [
      profile.manufacturer,
      profile.model,
    ].where((value) => value.trim().isNotEmpty).join(' ');

    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AstryxTokens.space2,
            runSpacing: AstryxTokens.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(label: statusLabel, status: status),
              Text(deviceName, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AstryxTokens.space3),
          Text(
            '${_gb(profile.memory.availableBytes)} GB RAM free of ${_gb(profile.memory.totalBytes)} GB · ${_gb(profile.storage.availableBytes)} GB storage free',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.astryx.textSecondary,
            ),
          ),
          if (loadedRamMb > 0) ...[
            const SizedBox(height: AstryxTokens.space1),
            Text(
              '${(loadedRamMb / 1024).toStringAsFixed(2)} GB currently used by a model',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.astryx.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AstryxTokens.space4),
          Text(
            compatible.isEmpty
                ? 'No optional download is compatible with this device.'
                : recommendation == null
                ? 'No optional download is safe to recommend right now.'
                : 'Recommended for everyday work: ${recommendation.artifact.displayName}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AstryxTokens.space2),
          Text(
            compatible.isEmpty
                ? 'Use a connected AI service instead; Nous will keep local model loading blocked.'
                : recommendation == null
                ? 'Free memory or let the device cool, then refresh the check.'
                : recommendation.artifact.summary,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.astryx.textSecondary,
            ),
          ),
          const SizedBox(height: AstryxTokens.space4),
          AppButton(
            label: 'Refresh device check',
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.text,
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }

  static String _gb(int bytes) =>
      (bytes / (1024 * 1024 * 1024)).toStringAsFixed(1);
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({
    required this.model,
    required this.state,
    required this.active,
    required this.onDownload,
    required this.onCancelDownload,
    required this.onLoad,
    required this.onUnload,
    required this.onSettings,
    this.onRemove,
  });

  final LocalModelInfo model;
  final LocalModelState state;
  final bool active;
  final VoidCallback onDownload;
  final VoidCallback onCancelDownload;
  final VoidCallback onLoad;
  final VoidCallback onUnload;
  final VoidCallback onSettings;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final downloading = state.isDownloading(model.id);
    final downloaded = model.isDownloaded;
    final statusLabel = downloading
        ? '${(state.getProgress(model.id) * 100).round()}% downloaded'
        : model.isLoadedInRam
        ? 'Active'
        : downloaded
        ? (active ? 'Selected' : 'Ready')
        : 'Not downloaded';

    return AppSurface(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Icon(
          model.type == LocalModelType.imageModel
              ? Icons.image_outlined
              : Icons.chat_bubble_outline_rounded,
        ),
        title: Text(model.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${model.formattedSize} · ${model.quantization}\n$statusLabel',
        ),
        children: [
          Divider(height: 1, color: context.astryx.border),
          const SizedBox(height: AstryxTokens.space4),
          if (model.description != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                model.description!.replaceFirst(RegExp(r'^[^A-Za-z0-9]+'), ''),
                style: TextStyle(color: context.astryx.textSecondary),
              ),
            ),
          if (downloading) ...[
            const SizedBox(height: AstryxTokens.space4),
            LinearProgressIndicator(value: state.getProgress(model.id)),
            const SizedBox(height: AstryxTokens.space2),
            AppButton(
              label: 'Cancel download',
              variant: AppButtonVariant.text,
              onPressed: onCancelDownload,
            ),
          ] else ...[
            const SizedBox(height: AstryxTokens.space4),
            Wrap(
              spacing: AstryxTokens.space2,
              runSpacing: AstryxTokens.space2,
              children: [
                if (!downloaded && model.downloadUrl != null)
                  AppButton(
                    label: 'Download model',
                    icon: Icons.download_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: onDownload,
                  ),
                if (downloaded &&
                    !model.isLoadedInRam &&
                    model.type != LocalModelType.imageModel)
                  AppButton(
                    label: 'Load and use',
                    icon: Icons.play_arrow_rounded,
                    variant: AppButtonVariant.secondary,
                    onPressed: onLoad,
                  ),
                if (model.isLoadedInRam)
                  AppButton(
                    label: 'Unload',
                    variant: AppButtonVariant.outlined,
                    onPressed: onUnload,
                  ),
                AppButton(
                  label: 'Settings',
                  variant: AppButtonVariant.text,
                  onPressed: onSettings,
                ),
                if (onRemove != null)
                  AppButton(
                    label: 'Remove',
                    variant: AppButtonVariant.text,
                    onPressed: onRemove,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SheetSlider extends StatelessWidget {
  const _SheetSlider({
    required this.title,
    required this.value,
    required this.valueLabel,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final double value;
  final String valueLabel;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title)),
            Text(valueLabel),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
        const SizedBox(height: AstryxTokens.space3),
      ],
    );
  }
}

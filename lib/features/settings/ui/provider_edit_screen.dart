import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/db/app_database.dart';
import '../../../core/models/chat_models.dart';
import '../../../core/storage/secure_keys.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../providers/application/providers_controller.dart';
import '../../providers/data/provider_registry.dart';
import '../../providers/domain/ai_provider.dart';
import '../../providers/domain/provider_config_policy.dart';
import '../../providers/domain/provider_types.dart';

class ProviderEditScreen extends ConsumerStatefulWidget {
  const ProviderEditScreen({super.key, this.configId});

  final String? configId;

  @override
  ConsumerState<ProviderEditScreen> createState() => _ProviderEditScreenState();
}

class _ProviderEditScreenState extends ConsumerState<ProviderEditScreen> {
  ProviderType _type = ProviderType.openai;
  ProviderType? _savedType;
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  final _keyController = TextEditingController();
  final _modelController = TextEditingController();
  bool _makeDefault = false;
  bool _supportsVision = true;
  bool _supportsJsonSchema = true;
  int _maxContextTokens = ProviderConfigPolicy.defaultMaxContextTokens;
  bool _busy = false;
  bool? _connectionWorks;
  String? _connectionMessage;

  bool get _editing => widget.configId != null;

  @override
  void initState() {
    super.initState();
    _setTypeDefaults(_type);
    _loadExisting();
  }

  void _setTypeDefaults(ProviderType type) {
    final capabilities = ProviderConfigPolicy.defaultsFor(type);
    _nameController.text = type.displayName;
    _urlController.text = type.defaultBaseUrl;
    _modelController.text = type.suggestedModels.firstOrNull ?? '';
    _supportsVision = capabilities.supportsVision;
    _supportsJsonSchema = capabilities.supportsJsonSchema;
    _maxContextTokens = capabilities.maxContextTokens;
  }

  void _clearConnectionResult() {
    if (_connectionWorks == null && _connectionMessage == null) return;
    setState(() {
      _connectionWorks = null;
      _connectionMessage = null;
    });
  }

  Future<void> _loadExisting() async {
    if (!_editing) return;
    final configs = await ref.read(providerConfigsProvider.future);
    final config = configs
        .where((item) => item.id == widget.configId)
        .firstOrNull;
    if (config == null || !mounted) return;
    setState(() {
      _type = ProviderTypeX.tryFromId(config.type) ?? ProviderType.custom;
      _savedType = _type;
      _nameController.text = config.name;
      _urlController.text = config.baseUrl;
      _modelController.text = config.defaultModel;
      _makeDefault = config.isDefault;
      _supportsVision = config.supportsVision;
      _supportsJsonSchema = config.supportsJsonSchema;
      _maxContextTokens = config.maxContextTokens;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _keyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  String? _validationError() {
    if (_nameController.text.trim().isEmpty) return 'Add a service name.';
    try {
      ProviderConfigPolicy.normalizeBaseUrl(_type, _urlController.text);
    } on FormatException catch (error) {
      return error.message;
    }
    final canReuseSavedKey = _editing && _type == _savedType;
    if (!_type.keyOptional &&
        !canReuseSavedKey &&
        _keyController.text.trim().isEmpty) {
      return 'Enter the API key for this service.';
    }
    if (_modelController.text.trim().isEmpty) return 'Choose a model.';
    return null;
  }

  Future<AIProvider?> _temporaryProvider() async {
    final error = _validationError();
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return null;
    }
    var key = _keyController.text.trim();
    if (key.isEmpty && widget.configId != null && _type == _savedType) {
      key =
          await ref
              .read(secureKeyStoreProvider)
              .readProviderKey(widget.configId!) ??
          '';
    }
    final config = ProviderConfig(
      id: widget.configId ?? 'preview',
      type: _type.id,
      name: _nameController.text.trim(),
      baseUrl: ProviderConfigPolicy.normalizeBaseUrl(
        _type,
        _urlController.text,
      ),
      defaultModel: _modelController.text.trim(),
      isDefault: false,
      hasKey: key.isNotEmpty,
      priorityOrder: 0,
      supportsVision: _supportsVision,
      supportsJsonSchema: _supportsJsonSchema,
      maxContextTokens: _maxContextTokens,
      cooldownUntilEpoch: 0,
      isEnabled: true,
      paramsJson: '{}',
      createdAt: DateTime.now(),
    );
    return ProviderRegistry.build(config, key.isEmpty ? null : key);
  }

  Future<void> _test() async {
    final provider = await _temporaryProvider();
    if (provider == null || !mounted) return;
    setState(() {
      _busy = true;
      _connectionWorks = null;
      _connectionMessage = null;
    });
    final error = await ref
        .read(providerActionsProvider)
        .testConnection(provider, model: _modelController.text.trim());
    if (!mounted) return;
    setState(() {
      _busy = false;
      _connectionWorks = error == null;
      _connectionMessage = error;
    });
  }

  Future<void> _chooseModel() async {
    final provider = await _temporaryProvider();
    if (provider == null || !mounted) return;
    setState(() => _busy = true);
    List<String> models;
    try {
      models = await ref.read(providerActionsProvider).fetchModels(provider);
    } catch (_) {
      models = _type.suggestedModels;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Live models could not be loaded. Showing known options instead.',
            ),
          ),
        );
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (models.isEmpty) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Choose a model',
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
            ),
            Expanded(
              child: ListView.builder(
                itemCount: models.length,
                itemBuilder: (context, index) => ListTile(
                  minTileHeight: 56,
                  title: Text(models[index]),
                  trailing: models[index] == _modelController.text.trim()
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.pop(context, models[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        _modelController.text = selected;
        _connectionWorks = null;
        _connectionMessage = null;
      });
    }
  }

  Future<void> _save() async {
    final error = _validationError();
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(providerActionsProvider)
          .saveProvider(
            id: widget.configId,
            type: _type,
            name: _nameController.text.trim(),
            baseUrl: _urlController.text.trim(),
            defaultModel: _modelController.text.trim(),
            params: const GenerationParams(),
            apiKey: _keyController.text.trim(),
            makeDefault: _makeDefault,
            supportsVision: _supportsVision,
            supportsJsonSchema: _supportsJsonSchema,
            maxContextTokens: _maxContextTokens,
          );
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This service could not be saved. Check the details and try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsPage(
      title: _editing ? 'Edit AI service' : 'Connect an AI service',
      description:
          'Nous uses this service for requests. Keys are stored in secure device storage.',
      children: [
        AppSection(
          title: 'Service',
          child: AppSurface(
            child: Column(
              children: [
                DropdownButtonFormField<ProviderType>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Service type'),
                  selectedItemBuilder: (context) => _visibleProviderTypes
                      .map(
                        (type) => Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            type.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  items: _visibleProviderTypes
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(
                            type.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (type) {
                    if (type == null) return;
                    setState(() {
                      _type = type;
                      _setTypeDefaults(type);
                      _connectionWorks = null;
                      _connectionMessage = null;
                    });
                  },
                ),
                const SizedBox(height: AstryxTokens.space4),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Name in Nous'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Access',
          child: AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _keyController,
                  obscureText: true,
                  autocorrect: false,
                  onChanged: (_) => _clearConnectionResult(),
                  decoration: InputDecoration(
                    labelText: _type.keyOptional
                        ? 'API key (optional)'
                        : 'API key',
                    hintText: _editing
                        ? 'Leave blank to keep the saved key'
                        : 'Paste the key from your service',
                  ),
                ),
                const SizedBox(height: AstryxTokens.space4),
                TextField(
                  controller: _modelController,
                  autocorrect: false,
                  onChanged: (_) => _clearConnectionResult(),
                  decoration: const InputDecoration(labelText: 'Model'),
                ),
                const SizedBox(height: AstryxTokens.space3),
                AppButton(
                  label: _busy ? 'Checking…' : 'Choose from service',
                  variant: AppButtonVariant.outlined,
                  onPressed: _busy ? null : _chooseModel,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Advanced',
          child: AppSurface(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              title: const Text('Connection and model details'),
              subtitle: const Text(
                'Change only when your service documents it',
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  onChanged: (_) => _clearConnectionResult(),
                  decoration: const InputDecoration(labelText: 'Service URL'),
                ),
                const SizedBox(height: AstryxTokens.space4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Model understands images'),
                  subtitle: const Text(
                    'Allows image requests to use this service',
                  ),
                  value: _supportsVision,
                  onChanged: (value) => setState(() {
                    _supportsVision = value;
                    _connectionWorks = null;
                    _connectionMessage = null;
                  }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Model supports structured actions'),
                  subtitle: const Text(
                    'Required for reliable tools and agent requests',
                  ),
                  value: _supportsJsonSchema,
                  onChanged: (value) => setState(() {
                    _supportsJsonSchema = value;
                    _connectionWorks = null;
                    _connectionMessage = null;
                  }),
                ),
                const SizedBox(height: AstryxTokens.space2),
                DropdownButtonFormField<int>(
                  key: ValueKey(_maxContextTokens),
                  initialValue: _maxContextTokens,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Maximum context',
                    helperText: 'Choose the limit published for this model',
                  ),
                  items: _contextChoices
                      .map(
                        (tokens) => DropdownMenuItem(
                          value: tokens,
                          child: Text(_contextLabel(tokens)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _maxContextTokens = value;
                      _connectionWorks = null;
                      _connectionMessage = null;
                    });
                  },
                ),
                const SizedBox(height: AstryxTokens.space2),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use for new requests by default'),
                  value: _makeDefault,
                  onChanged: (value) => setState(() => _makeDefault = value),
                ),
              ],
            ),
          ),
        ),
        if (_connectionWorks != null) ...[
          const SizedBox(height: AstryxTokens.space4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: _connectionWorks!
                    ? 'Connection works'
                    : 'Connection needs attention',
                status: _connectionWorks! ? AppStatus.success : AppStatus.error,
              ),
              if (_connectionMessage != null) ...[
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  _connectionMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: AstryxTokens.space6),
        AppButton(
          label: _editing ? 'Save service' : 'Connect service',
          icon: Icons.check_rounded,
          expanded: true,
          onPressed: _busy ? null : _save,
        ),
        const SizedBox(height: AstryxTokens.space3),
        AppButton(
          label: _busy ? 'Testing…' : 'Test connection',
          variant: AppButtonVariant.text,
          expanded: true,
          onPressed: _busy ? null : _test,
        ),
      ],
    );
  }

  static const _contextOptions = [8192, 16384, 32768, 65536, 131072, 1048576];

  static final _visibleProviderTypes = ProviderType.values
      .where((type) => type != ProviderType.mock)
      .toList(growable: false);

  List<int> get _contextChoices {
    final choices = {..._contextOptions, _maxContextTokens}.toList()..sort();
    return choices;
  }

  static String _contextLabel(int tokens) => switch (tokens) {
    1048576 => '1 million tokens',
    _ => '${tokens ~/ 1024}K tokens',
  };
}

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nous/app/theme/astryx_tokens.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/shared/widgets/app_icons.dart';
import 'package:nous/shared/widgets/app_button.dart';
import 'package:nous/features/agent/domain/agent_tool.dart';

class StorageSettingsScreen extends ConsumerStatefulWidget {
  const StorageSettingsScreen({super.key});

  @override
  ConsumerState<StorageSettingsScreen> createState() =>
      _StorageSettingsScreenState();
}

class _StorageSettingsScreenState extends ConsumerState<StorageSettingsScreen> {
  final List<String> _allowedFolders = [];
  late ConfirmationPolicy _policy = ConfirmationPolicy.destructiveOnly;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final prefs = ref.read(sharedPreferencesProvider);
    final storedFolders = prefs.getStringList('storage_allowed_folders') ?? [];
    final storedPolicy = prefs.getString('confirm_policy');
    setState(() {
      _allowedFolders.addAll(storedFolders);
      _policy = ConfirmationPolicyX.fromId(storedPolicy);
    });
  }

  Future<void> _pickFolder() async {
    final path = await FilePicker.getDirectoryPath();
    if (path != null && !_allowedFolders.contains(path)) {
      setState(() => _allowedFolders.add(path));
      await _save();
    }
  }

  Future<void> _removeFolder(String path) async {
    setState(() => _allowedFolders.remove(path));
    await _save();
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList('storage_allowed_folders', _allowedFolders);
    await prefs.setString('confirm_policy', _policy.id);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Storage & Permissions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Storage Sandboxing Info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.interactive,
              borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.shieldCheck, color: tokens.accent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Storage sandbox',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Agent file tools are limited to app storage, /Download/Nous, '
                  'and folders you explicitly add. Android may still deny a '
                  'shared folder until the scoped-storage bridge is available.',
                  style: TextStyle(color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'CONFIRMATION SAFETY LEVEL',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          for (final p in ConfirmationPolicy.values)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: _policy == p
                    ? tokens.accent.withValues(alpha: 0.12)
                    : tokens.interactive,
                borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
                border: Border.all(
                  color: _policy == p ? tokens.accent : tokens.border,
                ),
              ),
              child: ListTile(
                title: Text(p.label),
                trailing: _policy == p
                    ? Icon(AppIcons.checkCircle2, color: tokens.accent)
                    : null,
                onTap: () {
                  setState(() => _policy = p);
                  _save();
                },
              ),
            ),
          const SizedBox(height: 16),

          Text(
            'ALLOWED ROOT FOLDERS (${_allowedFolders.length})',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 8),

          if (_allowedFolders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No external folders added. Default app sandbox will be used.',
                style: TextStyle(color: tokens.textSecondary),
              ),
            )
          else
            for (final folder in _allowedFolders)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: tokens.interactive,
                  borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
                  border: Border.all(color: tokens.border),
                ),
                child: ListTile(
                  leading: Icon(AppIcons.folder, color: tokens.accent),
                  title: Text(folder, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(AppIcons.trash2, color: Colors.redAccent),
                    onPressed: () => _removeFolder(folder),
                  ),
                ),
              ),

          const SizedBox(height: 12),
          AppButton(
            label: 'Add Allowed Root Folder',
            icon: AppIcons.folderPlus,
            expanded: true,
            onPressed: _pickFolder,
          ),
        ],
      ),
    );
  }
}

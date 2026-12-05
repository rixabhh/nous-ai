import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/storage/prefs_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../agent/domain/agent_tool.dart';

class StorageSettingsScreen extends ConsumerStatefulWidget {
  const StorageSettingsScreen({super.key});

  @override
  ConsumerState<StorageSettingsScreen> createState() =>
      _StorageSettingsScreenState();
}

class _StorageSettingsScreenState extends ConsumerState<StorageSettingsScreen> {
  final List<String> _allowedFolders = [];
  ConfirmationPolicy _policy = ConfirmationPolicy.destructiveOnly;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    _allowedFolders.addAll(
      prefs.getStringList('storage_allowed_folders') ?? const [],
    );
    _policy = ConfirmationPolicyX.fromId(prefs.getString('confirm_policy'));
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList('storage_allowed_folders', _allowedFolders);
    await prefs.setString('confirm_policy', _policy.id);
  }

  Future<void> _setPolicy(ConfirmationPolicy policy) async {
    if (policy == ConfirmationPolicy.fullAccess) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Turn on full access?'),
          content: const Text(
            'Nous will run every enabled tool without asking again, including work sent from your authorized Telegram chat. Android may still require one-time system permissions. Keep the emergency stop available and use this only on a device you control.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep asking'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Turn on full access'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _policy = policy);
    await _save();
  }

  Future<void> _pickFolder() async {
    final path = await FilePicker.getDirectoryPath();
    if (path == null || _allowedFolders.contains(path)) return;
    setState(() => _allowedFolders.add(path));
    await _save();
  }

  Future<void> _removeFolder(String path) async {
    setState(() => _allowedFolders.remove(path));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsPage(
      title: 'Control and permissions',
      description:
          'Choose when Nous pauses. Android system access is granted separately during setup.',
      children: [
        AppSection(
          title: 'Approval mode',
          description:
              'Full access removes Nous prompts for local and authorized Telegram work.',
          child: AppSurface(
            padding: EdgeInsets.zero,
            child: RadioGroup<ConfirmationPolicy>(
              groupValue: _policy,
              onChanged: (value) {
                if (value == null) return;
                _setPolicy(value);
              },
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < ConfirmationPolicy.values.length;
                    index++
                  ) ...[
                    RadioListTile<ConfirmationPolicy>(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AstryxTokens.space4,
                        vertical: AstryxTokens.space1,
                      ),
                      title: Text(ConfirmationPolicy.values[index].label),
                      subtitle: Text(switch (ConfirmationPolicy.values[index]) {
                        ConfirmationPolicy.alwaysAsk =>
                          'Pause before every tool is used',
                        ConfirmationPolicy.destructiveOnly =>
                          'Pause before external or destructive actions',
                        ConfirmationPolicy.fullAccess =>
                          'Run enabled tools without Nous approval prompts',
                      }),
                      value: ConfirmationPolicy.values[index],
                    ),
                    if (index != ConfirmationPolicy.values.length - 1)
                      Divider(height: 1, color: context.astryx.border),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Folders Nous may use',
          description: _allowedFolders.isEmpty
              ? 'No extra folders are available.'
              : '${_allowedFolders.length} extra folder${_allowedFolders.length == 1 ? '' : 's'} available.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_allowedFolders.isNotEmpty)
                AppSurface(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (
                        var index = 0;
                        index < _allowedFolders.length;
                        index++
                      ) ...[
                        ListTile(
                          minTileHeight: 64,
                          leading: const Icon(Icons.folder_outlined),
                          title: Text(
                            _allowedFolders[index],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'Remove folder access',
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () =>
                                _removeFolder(_allowedFolders[index]),
                          ),
                        ),
                        if (index != _allowedFolders.length - 1)
                          Divider(
                            height: 1,
                            indent: 56,
                            color: context.astryx.border,
                          ),
                      ],
                    ],
                  ),
                ),
              if (_allowedFolders.isNotEmpty)
                const SizedBox(height: AstryxTokens.space4),
              AppButton(
                label: 'Add a folder',
                icon: Icons.create_new_folder_outlined,
                expanded: true,
                onPressed: _pickFolder,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

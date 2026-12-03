import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/db/app_database.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';

class AboutExportScreen extends ConsumerWidget {
  const AboutExportScreen({super.key});

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    final db = ref.read(appDatabaseProvider);
    final conversations = await db.conversationsDao.getAll();
    final export = <Map<String, dynamic>>[];
    for (final conversation in conversations) {
      final messages = await db.messagesDao.getForConversation(conversation.id);
      export.add({
        'conversation': {
          'id': conversation.id,
          'title': conversation.title,
          'personaId': conversation.personaId,
          'createdAt': conversation.createdAt.toIso8601String(),
          'updatedAt': conversation.updatedAt.toIso8601String(),
        },
        'messages': messages
            .map(
              (message) => {
                'id': message.id,
                'role': message.role,
                'content': message.content,
                'toolName': message.toolName,
                'createdAt': message.createdAt.toIso8601String(),
              },
            )
            .toList(),
      });
    }
    await Clipboard.setData(
      ClipboardData(text: const JsonEncoder.withIndent('  ').convert(export)),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            conversations.isEmpty
                ? 'There is no conversation history to export.'
                : '${conversations.length} conversation${conversations.length == 1 ? '' : 's'} copied as JSON.',
          ),
        ),
      );
    }
  }

  Future<void> _deleteHistory(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete conversation history?'),
        content: const Text(
          'This permanently removes conversations and messages from this device. Connections, keys, and other settings remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep history'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete history'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final db = ref.read(appDatabaseProvider);
    await db.customStatement('DELETE FROM messages;');
    await db.customStatement('DELETE FROM conversations;');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conversation history deleted.')),
      );
    }
  }

  Future<void> _openProject(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse('https://github.com/rixabhh/nous-ai'),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The project page could not be opened.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSettingsPage(
      title: 'Data and about',
      description: 'Review app information and manage local conversation data.',
      children: [
        AppSurface(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppLogo(size: 52),
              const SizedBox(width: AstryxTokens.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nous', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AstryxTokens.space1),
                    Text(
                      'Version 1.0.0 · Build 1',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.astryx.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AstryxTokens.space2),
                    const Text(
                      'A local-first workspace for guided AI tasks with explicit approvals.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Your data',
          description: 'Exports are copied to the clipboard in JSON format.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                label: 'Copy conversation export',
                icon: Icons.copy_all_outlined,
                expanded: true,
                onPressed: () => _exportData(context, ref),
              ),
              const SizedBox(height: AstryxTokens.space3),
              AppButton(
                label: 'Delete conversation history',
                icon: Icons.delete_outline_rounded,
                variant: AppButtonVariant.outlined,
                expanded: true,
                onPressed: () => _deleteHistory(context, ref),
              ),
            ],
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Project',
          child: AppSurface(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: 68,
              leading: const Icon(Icons.code_rounded),
              title: const Text('View the open-source project'),
              subtitle: const Text('github.com/rixabhh/nous-ai'),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () => _openProject(context),
            ),
          ),
        ),
      ],
    );
  }
}

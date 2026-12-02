import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../agent/domain/agent_tool.dart';
import '../../mcp/application/mcp_controller.dart';
import '../../mcp/data/mcp_connection_manager.dart';
import '../../mcp/ui/connect_mcp_sheet.dart';

class McpSettingsScreen extends ConsumerWidget {
  const McpSettingsScreen({super.key});

  Future<void> _deleteServer(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this connection?'),
        content: Text(
          '$name and its stored connection headers will be removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep connection'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(mcpActionsProvider).deleteServer(id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servers = ref.watch(mcpServersProvider).valueOrNull ?? const [];
    final connections = ref.watch(mcpConnectionsProvider);

    return AppSettingsPage(
      title: 'Connections',
      description:
          'Advanced: connect compatible tool servers that let Nous work with external systems.',
      actions: [
        IconButton(
          tooltip: 'Add connection',
          onPressed: () => ConnectMcpSheet.show(context),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      children: [
        if (servers.isEmpty)
          AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.hub_outlined,
                  size: 28,
                  color: context.astryx.textSecondary,
                ),
                const SizedBox(height: AstryxTokens.space4),
                Text(
                  'No external connections',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  'Add one only when a service specifically provides a compatible connection URL.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space6),
                AppButton(
                  label: 'Add a connection',
                  icon: Icons.add_rounded,
                  onPressed: () => ConnectMcpSheet.show(context),
                ),
              ],
            ),
          )
        else ...[
          for (final server in servers) ...[
            Builder(
              builder: (context) {
                final connection = connections[server.id];
                final tools = connection?.tools ?? const <AgentTool>[];
                final (status, label) = switch (connection?.status) {
                  McpStatus.connected => (AppStatus.success, 'Connected'),
                  McpStatus.connecting ||
                  McpStatus.reconnecting => (AppStatus.info, 'Connecting'),
                  McpStatus.error => (AppStatus.error, 'Needs attention'),
                  _ => (AppStatus.neutral, 'Offline'),
                };
                final forced = McpActions.forcedConfirmations(server);

                return AppSurface(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    key: PageStorageKey(server.id),
                    tilePadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    title: Text(server.name),
                    subtitle: Text(
                      '${tools.length} available tool${tools.length == 1 ? '' : 's'}',
                    ),
                    leading: const Icon(Icons.hub_outlined),
                    trailing: StatusPill(label: label, status: status),
                    children: [
                      Divider(height: 1, color: context.astryx.border),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Use this connection'),
                        subtitle: Text(server.url),
                        value: server.enabled,
                        onChanged: (value) => ref
                            .read(mcpActionsProvider)
                            .setEnabled(server, value),
                      ),
                      Row(
                        children: [
                          AppButton(
                            label: 'Reconnect',
                            variant: AppButtonVariant.outlined,
                            onPressed: () => ref
                                .read(mcpConnectionsProvider.notifier)
                                .reconnect(server),
                          ),
                          const SizedBox(width: AstryxTokens.space2),
                          AppButton(
                            label: 'Remove',
                            variant: AppButtonVariant.text,
                            onPressed: () => _deleteServer(
                              context,
                              ref,
                              server.id,
                              server.name,
                            ),
                          ),
                        ],
                      ),
                      if (connection?.status == McpStatus.error) ...[
                        const SizedBox(height: AstryxTokens.space4),
                        Text(
                          'Connection failed. Check the URL, authentication, and network.',
                          style: TextStyle(color: context.astryx.textError),
                        ),
                      ],
                      if (tools.isNotEmpty) ...[
                        const SizedBox(height: AstryxTokens.space6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Available tools',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: AstryxTokens.space2),
                        for (final tool in tools)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              tool.name.replaceFirst('mcp__${server.id}__', ''),
                            ),
                            subtitle: Text(
                              tool.risk == ToolRisk.safe
                                  ? tool.description
                                  : '${tool.description}\n${tool.risk == ToolRisk.destructive ? 'Sensitive action' : 'External action'}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            value: forced.contains(tool.name),
                            onChanged: (value) => ref
                                .read(mcpActionsProvider)
                                .setToolConfirmation(
                                  server,
                                  tool.name.replaceFirst(
                                    'mcp__${server.id}__',
                                    '',
                                  ),
                                  value,
                                ),
                            secondary: Icon(
                              tool.risk == ToolRisk.safe
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.approval_outlined,
                              color: context.astryx.textSecondary,
                            ),
                          ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AstryxTokens.space4),
          ],
          AppButton(
            label: 'Add another connection',
            icon: Icons.add_rounded,
            expanded: true,
            onPressed: () => ConnectMcpSheet.show(context),
          ),
        ],
      ],
    );
  }
}

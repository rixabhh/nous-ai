import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../conversations/application/conversations_controller.dart';
import '../application/mcp_controller.dart';

class McpToggleMenu extends ConsumerWidget {
  const McpToggleMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servers = ref.watch(mcpServersProvider).valueOrNull ?? const [];
    final conversationId = ref.watch(currentConversationIdProvider);
    final conversation = ref.watch(currentConversationProvider).valueOrNull;
    if (servers.isEmpty || conversationId == null) {
      return const SizedBox.shrink();
    }

    final enabled = conversation?.enabledMcpServerIds ?? const <String>{};
    return PopupMenuButton<String>(
      tooltip: 'External connections for this conversation',
      icon: const Icon(Icons.hub_outlined),
      onSelected: (serverId) async {
        final next = Set<String>.from(enabled);
        next.contains(serverId) ? next.remove(serverId) : next.add(serverId);
        await ref
            .read(conversationActionsProvider)
            .updateEnabledMcpServers(conversationId, next);
      },
      itemBuilder: (context) => [
        const PopupMenuItem<String>(
          enabled: false,
          child: Text('Connections for this conversation'),
        ),
        for (final server in servers)
          CheckedPopupMenuItem<String>(
            value: server.id,
            checked: enabled.contains(server.id),
            child: Text(server.name),
          ),
      ],
    );
  }
}

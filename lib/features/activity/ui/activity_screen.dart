import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_icons.dart';
import '../../chat/application/chat_controller.dart';
import '../../chat/ui/chat_screen.dart';
import '../../chat/ui/widgets/conversation_list.dart';
import '../../chat/ui/widgets/execution_mode_menu.dart';
import '../../conversations/application/conversations_controller.dart';
import '../../mcp/ui/mcp_toggle_menu.dart';

/// Conversation, execution, and trace workspace.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  void _startNew(WidgetRef ref) {
    HapticFeedback.lightImpact();
    ref.read(currentConversationIdProvider.notifier).state = null;
  }

  Future<void> _showHistory(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.86,
        child: _ConversationHistoryPanel(
          onSelected: () => Navigator.of(sheetContext).pop(),
          onNew: () {
            _startNew(ref);
            Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showHistoryPane = constraints.maxWidth >= 960;
          return Row(
            children: [
              if (showHistoryPane) ...[
                SizedBox(
                  width: 304,
                  child: _ConversationHistoryPanel(onNew: () => _startNew(ref)),
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(
                child: Column(
                  children: [
                    _ActivityHeader(
                      showHistoryButton: !showHistoryPane,
                      onShowHistory: () => _showHistory(context, ref),
                      onNew: () => _startNew(ref),
                    ),
                    const Divider(height: 1),
                    const Expanded(child: ChatScreen()),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActivityHeader extends ConsumerWidget {
  const _ActivityHeader({
    required this.showHistoryButton,
    required this.onShowHistory,
    required this.onNew,
  });

  final bool showHistoryButton;
  final VoidCallback onShowHistory;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.astryx;
    final conversation = ref.watch(currentConversationProvider).valueOrNull;
    final chatState = ref.watch(chatControllerProvider);
    final activeId = ref.watch(currentConversationIdProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Column(
        children: [
          Row(
            children: [
              if (showHistoryButton)
                IconButton(
                  tooltip: 'Conversation history',
                  onPressed: onShowHistory,
                  icon: const Icon(Icons.history_rounded),
                ),
              const SizedBox(width: AstryxTokens.space1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Activity',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      conversation?.title ?? 'New conversation',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (activeId != null || chatState.runId != null)
                _ActivityMoreMenu(
                  conversationId: activeId,
                  runId: chatState.runId,
                ),
              IconButton(
                tooltip: 'New conversation',
                onPressed: onNew,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: AstryxTokens.space1),
          Row(
            children: [
              const ExecutionModeMenu(),
              const SizedBox(width: AstryxTokens.space3),
              if (chatState.status != null)
                Expanded(
                  child: Text(
                    chatState.status!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                )
              else
                const Spacer(),
              if (chatState.agentMode) const McpToggleMenu(),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityMoreMenu extends ConsumerWidget {
  const _ActivityMoreMenu({this.conversationId, this.runId});

  final String? conversationId;
  final String? runId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Activity actions',
      icon: const Icon(AppIcons.moreVertical),
      onSelected: (value) async {
        switch (value) {
          case 'branch':
            final sourceId = conversationId;
            if (sourceId == null) return;
            final newId = await ref
                .read(conversationActionsProvider)
                .branch(sourceId);
            ref.read(currentConversationIdProvider.notifier).state = newId;
            if (context.mounted) context.go('${AppRoutes.chat}/$newId');
          case 'run':
            final id = runId;
            if (id != null && context.mounted) {
              context.push('${AppRoutes.agentRun}/$id');
            }
        }
      },
      itemBuilder: (context) => [
        if (conversationId != null)
          const PopupMenuItem(
            value: 'branch',
            child: Text('Duplicate as new conversation'),
          ),
        if (runId != null)
          const PopupMenuItem(value: 'run', child: Text('Review execution')),
      ],
    );
  }
}

class _ConversationHistoryPanel extends ConsumerStatefulWidget {
  const _ConversationHistoryPanel({this.onSelected, required this.onNew});

  final VoidCallback? onSelected;
  final VoidCallback onNew;

  @override
  ConsumerState<_ConversationHistoryPanel> createState() =>
      _ConversationHistoryPanelState();
}

class _ConversationHistoryPanelState
    extends ConsumerState<_ConversationHistoryPanel> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final conversations = ref.watch(conversationsProvider);
    final currentId = ref.watch(currentConversationIdProvider);

    return ColoredBox(
      color: tokens.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Conversations',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onNew,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search conversations',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: conversations.when(
              data: (items) => ConversationList(
                items: items,
                query: _query,
                currentId: currentId,
                onSelected: widget.onSelected,
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load conversations. Try again in a moment.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

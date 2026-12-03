import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nous/app/theme/app_theme.dart';
import 'package:nous/app/theme/astryx_tokens.dart';
import 'package:nous/core/db/app_database.dart' show Message;
import 'package:nous/core/models/chat_models.dart';
import 'package:nous/shared/widgets/app_icons.dart';
import 'package:nous/features/chat/application/chat_controller.dart';
import 'package:nous/features/chat/ui/widgets/markdown_message.dart';

/// Conversation message with compact tools and accessible message actions.
class MessageBubble extends ConsumerWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
    this.isLastAssistant = false,
  });

  final Message message;
  final bool isStreaming;
  final bool isLastAssistant;

  List<ToolCallInfo> _getToolCalls() {
    if (message.toolCallsJson == null || message.toolCallsJson!.isEmpty) {
      return const [];
    }
    try {
      final list = jsonDecode(message.toolCallsJson!) as List;
      return list
          .map((e) => ToolCallInfo.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.astryx;
    final isUser = message.role == 'user';
    final isTool = message.role == 'tool';

    // Tool messages are incorporated into the assistant message or inspected via modal
    if (isTool) return const SizedBox.shrink();

    final toolCalls = !isUser ? _getToolCalls() : const <ToolCallInfo>[];
    final maxWidth = isUser ? 560.0 : 760.0;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: isUser
            ? BoxDecoration(
                color: tokens.accentMuted,
                borderRadius: BorderRadius.circular(
                  AstryxTokens.radiusContainer,
                ),
                border: Border.all(color: tokens.accent.withValues(alpha: .4)),
              )
            : null,
        padding: EdgeInsets.symmetric(
          horizontal: isUser ? 14 : 4,
          vertical: isUser ? 10 : 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!isUser && toolCalls.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _showToolInspectorSheet(context, toolCalls);
                  },
                  icon: const Icon(AppIcons.wrench, size: 18),
                  label: Text(
                    'Review ${toolCalls.length} action${toolCalls.length == 1 ? '' : 's'}',
                  ),
                ),
              ),
              const SizedBox(height: AstryxTokens.space1),
            ],

            if (message.attachmentsJson != null) ...[
              _AttachmentChips(json: message.attachmentsJson!),
              const SizedBox(height: 6),
            ],

            // Content
            if (message.content.isEmpty && isStreaming)
              _ThinkingState(color: tokens.accent)
            else if (isUser)
              SelectableText(
                message.content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 14,
                  height: 1.35,
                ),
              )
            else
              MarkdownMessage(
                text: message.content + (isStreaming ? ' ▍' : ''),
              ),

            const SizedBox(height: 4),

            // Message actions
            if (isUser)
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _ActionIcon(
                    icon: AppIcons.copy,
                    tooltip: 'Copy',
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: message.content));
                    },
                  ),
                  _ActionIcon(
                    icon: AppIcons.edit,
                    tooltip: 'Edit & resend',
                    onTap: () => _editAndResend(context, ref),
                  ),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionIcon(
                    icon: AppIcons.copy,
                    tooltip: 'Copy response',
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: message.content));
                    },
                  ),
                  if (isLastAssistant && !isStreaming)
                    _ActionIcon(
                      icon: AppIcons.rotateCcw,
                      tooltip: 'Generate another response',
                      onTap: () => ref
                          .read(chatControllerProvider.notifier)
                          .regenerate(),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _editAndResend(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: message.content);
    final newText = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit message'),
        content: TextField(
          controller: controller,
          maxLines: null,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    if (newText != null && newText.trim().isNotEmpty) {
      await ref
          .read(chatControllerProvider.notifier)
          .editAndResend(message, newText.trim());
    }
  }
}

/// Opens the detailed action sheet for this response.
void _showToolInspectorSheet(
  BuildContext context,
  List<ToolCallInfo> toolCalls,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ToolInspectorSheet(toolCalls: toolCalls),
  );
}

/// Bottom sheet detailing tool executions in a compact agent-console layout.
class _ToolInspectorSheet extends StatelessWidget {
  const _ToolInspectorSheet({required this.toolCalls});

  final List<ToolCallInfo> toolCalls;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final theme = Theme.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.textSecondary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: tokens.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: tokens.accent.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Icon(AppIcons.wrench, size: 16, color: tokens.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Actions used', style: theme.textTheme.titleMedium),
                    Text(
                      '${toolCalls.length} action${toolCalls.length == 1 ? '' : 's'} completed for this response',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close action details',
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tool calls list
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: toolCalls.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tool = toolCalls[index];
                final isError = tool.isError ?? false;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tokens.codeSurface,
                    borderRadius: BorderRadius.circular(
                      AstryxTokens.radiusElement,
                    ),
                    border: Border.all(
                      color: isError
                          ? tokens.error.withValues(alpha: 0.4)
                          : tokens.border,
                      width: 0.8,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tool header
                      Row(
                        children: [
                          Icon(
                            isError
                                ? AppIcons.alertCircle
                                : AppIcons.checkCircle2,
                            size: 14,
                            color: isError ? tokens.error : tokens.success,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tool.name,
                              style: AppTheme.mono(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: (isError ? tokens.error : tokens.success)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isError ? 'Failed' : 'Complete',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isError ? tokens.error : tokens.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Arguments
                      if (tool.argumentsJson.isNotEmpty &&
                          tool.argumentsJson != '{}') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Inputs',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: tokens.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Clipboard.setData(
                                  ClipboardData(text: tool.argumentsJson),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Inputs copied'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: const Text('Copy inputs'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tokens.interactive,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: tokens.border,
                              width: 0.6,
                            ),
                          ),
                          child: SelectableText(
                            tool.argumentsJson,
                            style: AppTheme.mono(
                              fontSize: 12,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Result / Output
                      if (tool.result != null && tool.result!.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Result',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: tokens.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Clipboard.setData(
                                  ClipboardData(text: tool.result!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Result copied'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: const Text('Copy result'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxHeight: 180),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tokens.interactive,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isError
                                  ? tokens.error.withValues(alpha: 0.3)
                                  : tokens.border,
                              width: 0.6,
                            ),
                          ),
                          child: SingleChildScrollView(
                            child: SelectableText(
                              tool.result!,
                              style: AppTheme.mono(
                                fontSize: 12,
                                color: isError
                                    ? tokens.error
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      iconSize: 18,
      color: context.astryx.textSecondary,
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      icon: Icon(icon),
    );
  }
}

/// Attachment chips rendered above message text.
class _AttachmentChips extends StatelessWidget {
  const _AttachmentChips({required this.json});

  final String json;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    List<AttachmentMeta> attachments;
    try {
      attachments = [
        for (final raw in jsonDecode(json) as List)
          AttachmentMeta.fromJson(raw as Map<String, dynamic>),
      ];
    } on FormatException {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final a in attachments)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
              border: Border.all(color: tokens.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  a.isImage ? AppIcons.image : AppIcons.file,
                  size: 13,
                  color: tokens.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(a.name, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}

/// Compact in-progress state for a pending response.
class _ThinkingState extends StatelessWidget {
  const _ThinkingState({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Working…',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
        ),
      ),
    );
  }
}

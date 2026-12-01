import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/astryx_tokens.dart';
import '../../../../shared/widgets/app_icons.dart';
import '../../application/chat_controller.dart';

/// Compact execution-mode selector for command and activity contexts.
class ExecutionModeMenu extends ConsumerWidget {
  const ExecutionModeMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(
      chatControllerProvider.select((state) => state.currentMode),
    );
    final (label, icon) = _modePresentation(mode);

    return PopupMenuButton<ChatMode>(
      tooltip: 'Choose how Nous helps',
      initialValue: mode,
      position: PopupMenuPosition.under,
      onSelected: ref.read(chatControllerProvider.notifier).setChatMode,
      itemBuilder: (context) => ChatMode.values.map((candidate) {
        final (candidateLabel, candidateIcon) = _modePresentation(candidate);
        return PopupMenuItem(
          value: candidate,
          child: Row(
            children: [
              Icon(candidateIcon, size: 20),
              const SizedBox(width: AstryxTokens.space3),
              Expanded(child: Text(candidateLabel)),
              if (candidate == mode)
                Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: context.astryx.textAccent,
                ),
            ],
          ),
        );
      }).toList(),
      child: Semantics(
        button: true,
        label: 'How Nous helps: $label',
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AstryxTokens.minimumTapTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: context.astryx.interactive,
            borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
            border: Border.all(color: context.astryx.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: context.astryx.textAccent),
              const SizedBox(width: AstryxTokens.space2),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(width: AstryxTokens.space1),
              Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: context.astryx.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  (String, IconData) _modePresentation(ChatMode mode) => switch (mode) {
    ChatMode.chat => ('Answer', AppIcons.messageSquare),
    ChatMode.agent => ('Act', AppIcons.play),
    ChatMode.local => ('On device', AppIcons.cpu),
  };
}

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nous/app/router.dart';
import 'package:nous/app/theme/astryx_tokens.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/shared/widgets/app_icons.dart';
import 'package:nous/shared/widgets/app_button.dart';
import 'package:nous/shared/widgets/confirm_action_sheet.dart';
import 'package:nous/shared/widgets/app_surface.dart';
import 'package:nous/features/conversations/application/conversations_controller.dart';
import 'package:nous/features/providers/application/providers_controller.dart';
import 'package:nous/features/chat/application/chat_controller.dart';
import 'package:nous/features/chat/ui/widgets/agent_timeline.dart';
import 'package:nous/features/chat/ui/widgets/chat_input_bar.dart';
import 'package:nous/features/chat/ui/widgets/message_bubble.dart';
import 'package:nous/features/local_models/data/local_model_info.dart';
import 'package:nous/features/local_models/data/local_model_store.dart';

/// Messages for the open conversation.
final messagesProvider = StreamProvider<List<Message>>((ref) {
  final id = ref.watch(currentConversationIdProvider);
  if (id == null) return Stream.value(const <Message>[]);
  return ref.watch(appDatabaseProvider).messagesDao.watchForConversation(id);
});

/// Main chat surface.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scrollController = ScrollController();
  bool _autoScrollEnabled = true;
  bool _showScrollToBottomBtn = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollChanged);
    // Install the confirmation bridge between the agent engine and the UI.
    ref.read(chatControllerProvider.notifier).confirmHandler = (tool, call) =>
        ConfirmActionSheet.show(
          context,
          title: 'Run ${tool.name}?',
          description: tool.description,
          arguments: _decodeArgs(call.argumentsJson),
        );
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final isNearBottom = (maxScroll - currentScroll) <= 80;

    if (isNearBottom != _autoScrollEnabled ||
        (!isNearBottom) != _showScrollToBottomBtn) {
      setState(() {
        _autoScrollEnabled = isNearBottom;
        _showScrollToBottomBtn = !isNearBottom;
      });
    }
  }

  Map<String, dynamic> _decodeArgs(String json) {
    try {
      final decoded = jsonDecode(json);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return {'raw': json};
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScrollChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatControllerProvider);
    final messages = ref.watch(messagesProvider).valueOrNull ?? const [];
    final configs = ref.watch(providerConfigsProvider).valueOrNull ?? const [];
    final localStore = ref.watch(localModelStoreProvider);
    final activeLocal = localStore.activeModel;
    final hasProvider = configs.isNotEmpty;
    final localReady = activeLocal?.isLoadedInRam ?? false;
    final inputEnabled = hasProvider || chatState.demoMode || localReady;

    // Follow streaming text live
    if (chatState.isGenerating && _autoScrollEnabled) {
      _scrollToBottom(animated: false);
    }

    // Surface errors & follow stream lifecycle events
    ref.listen(chatControllerProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
        ref.read(chatControllerProvider.notifier).clearError();
      }

      if (prev?.isGenerating != true && next.isGenerating == true) {
        _autoScrollEnabled = true;
        _showScrollToBottomBtn = false;
        _scrollToBottom(animated: true);
      } else if (next.isGenerating && _autoScrollEnabled) {
        _scrollToBottom(animated: false);
      } else if (prev?.isGenerating == true && next.isGenerating == false) {
        if (_autoScrollEnabled) {
          _scrollToBottom(animated: true);
        }
      }
    });

    ref.listen(messagesProvider, (prev, next) {
      final prevLen = prev?.valueOrNull?.length ?? 0;
      final nextLen = next.valueOrNull?.length ?? 0;
      if (nextLen > prevLen && _autoScrollEnabled) {
        _scrollToBottom(animated: true);
      }
    });

    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          if (chatState.localMode)
            _LocalModelStatusBanner(
              model: activeLocal,
              onTap: () => context.push(AppRoutes.settingsLocalModels),
            ),

          Expanded(
            child: !inputEnabled
                ? _ActivityBlankState(
                    icon: Icons.cloud_outlined,
                    title: 'Connect an AI service to continue',
                    message:
                        'Your conversations stay here. Connect a service once, then return to start or continue work.',
                    actionLabel: 'Connect AI service',
                    onAction: () => context.push(AppRoutes.settingsProviders),
                  )
                : (messages.isEmpty && chatState.streamingText.isEmpty)
                ? _ActivityBlankState(
                    icon: chatState.localMode
                        ? (activeLocal?.type == LocalModelType.imageModel
                              ? AppIcons.image
                              : AppIcons.cpu)
                        : (chatState.agentMode
                              ? AppIcons.play
                              : AppIcons.messageSquare),
                    title: chatState.localMode
                        ? (activeLocal?.type == LocalModelType.imageModel
                              ? 'Create on this device'
                              : 'Ready on this device')
                        : (chatState.agentMode
                              ? 'Ready to act'
                              : 'Start a new request'),
                    message: chatState.localMode
                        ? (activeLocal != null
                              ? (activeLocal.isLoadedInRam
                                    ? '${activeLocal.name} is loaded and ready. Your request stays on this device.'
                                    : '${activeLocal.name} must be loaded before it can answer.')
                              : 'Choose and load a compatible model before using on-device mode.')
                        : (chatState.agentMode
                              ? 'Describe the outcome below. Nous will pause before any sensitive action.'
                              : 'Write below to begin. Use Home when you want readiness and setup guidance.'),
                    actionLabel: chatState.localMode && !localReady
                        ? 'Choose on-device model'
                        : null,
                    onAction: chatState.localMode && !localReady
                        ? () => context.push(AppRoutes.settingsLocalModels)
                        : null,
                  )
                : Stack(
                    children: [
                      Positioned.fill(
                        child: Builder(
                          builder: (context) {
                            final visibleMessages = messages
                                .where((m) => m.role != 'tool')
                                .toList();
                            return ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
                              itemCount:
                                  visibleMessages.length +
                                  (chatState.isGenerating
                                      ? (chatState.agentMode ? 2 : 1)
                                      : 0),
                              itemBuilder: (context, index) {
                                if (index < visibleMessages.length) {
                                  final message = visibleMessages[index];
                                  final isLastAssistant =
                                      message.role == 'assistant' &&
                                      index == visibleMessages.length - 1;
                                  return MessageBubble(
                                    key: ValueKey(message.id),
                                    message: message,
                                    isLastAssistant: isLastAssistant,
                                  );
                                }

                                final extraIndex =
                                    index - visibleMessages.length;

                                if (chatState.agentMode) {
                                  // In Agent Mode:
                                  // extraIndex 0 -> Live Agent execution status
                                  // extraIndex 1 -> Streaming reply container
                                  if (extraIndex == 0) {
                                    return AgentTimeline(
                                      steps: chatState.steps,
                                      running: chatState.isGenerating,
                                    );
                                  } else {
                                    return _StreamingBubble(
                                      text: chatState.streamingText,
                                    );
                                  }
                                } else {
                                  // Non-Agent Mode:
                                  if (chatState.isGeneratingImage) {
                                    return _ImageGenerationLoadingCard(
                                      prompt:
                                          chatState.imageGenerationPrompt ?? '',
                                    );
                                  }
                                  return _StreamingBubble(
                                    text: chatState.streamingText,
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                      if (_showScrollToBottomBtn)
                        Positioned(
                          bottom: 12,
                          right: 16,
                          child: _ScrollToBottomFloatingButton(
                            isGenerating: chatState.isGenerating,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _autoScrollEnabled = true;
                                _showScrollToBottomBtn = false;
                              });
                              _scrollToBottom(animated: true);
                            },
                          ),
                        ),
                    ],
                  ),
          ),
          ChatInputBar(enabled: inputEnabled),
        ],
      ),
    );
  }
}

class _ActivityBlankState extends StatelessWidget {
  const _ActivityBlankState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AppSurface(
            padding: const EdgeInsets.all(AstryxTokens.space6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 24, color: context.astryx.textSecondary),
                const SizedBox(height: AstryxTokens.space4),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AstryxTokens.space5),
                  AppButton(
                    label: actionLabel!,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating Scroll-to-Bottom Button with streaming badge indicator
class _ScrollToBottomFloatingButton extends StatelessWidget {
  const _ScrollToBottomFloatingButton({
    required this.onTap,
    required this.isGenerating,
  });

  final VoidCallback onTap;
  final bool isGenerating;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: tokens.codeSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isGenerating
                  ? tokens.accent.withValues(alpha: 0.6)
                  : tokens.border,
              width: 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isGenerating) ...[
                Icon(Icons.sync_rounded, size: 16, color: tokens.textAccent),
                const SizedBox(width: AstryxTokens.space1),
                Text('Working', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(width: AstryxTokens.space1),
              ],
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Active Local Model Status Bar with Glowing Green Dot
class _LocalModelStatusBanner extends StatelessWidget {
  const _LocalModelStatusBanner({required this.model, required this.onTap});

  final LocalModelInfo? model;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final isLoaded = model?.isLoadedInRam ?? false;
    final isImage = model?.type == LocalModelType.imageModel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Material(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
        child: InkWell(
          borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AstryxTokens.minimumTapTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AstryxTokens.space3,
              vertical: AstryxTokens.space2,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
              border: Border.all(color: tokens.border),
            ),
            child: Row(
              children: [
                Icon(
                  isImage ? Icons.image_outlined : Icons.memory_rounded,
                  size: 20,
                  color: tokens.textSecondary,
                ),
                const SizedBox(width: AstryxTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        model?.name ?? 'No on-device model selected',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: AstryxTokens.space1),
                      Text(
                        isLoaded
                            ? '${isImage ? 'Image model' : 'Language model'} · ${model!.formattedRamUsage} · Ready'
                            : 'Choose or load a model to continue',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AstryxTokens.space2),
                Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Live bubble for the in-flight assistant reply.
class _StreamingBubble extends StatelessWidget {
  const _StreamingBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final fake = Message(
      id: 'streaming',
      conversationId: '',
      role: 'assistant',
      content: text,
      createdAt: DateTime.now(),
    );
    return MessageBubble(message: fake, isStreaming: true);
  }
}

/// Live dedicated image generation card with fill bar and live elapsed time.
class _ImageGenerationLoadingCard extends StatefulWidget {
  const _ImageGenerationLoadingCard({required this.prompt});

  final String prompt;

  @override
  State<_ImageGenerationLoadingCard> createState() =>
      _ImageGenerationLoadingCardState();
}

class _ImageGenerationLoadingCardState
    extends State<_ImageGenerationLoadingCard>
    with SingleTickerProviderStateMixin {
  late Stopwatch _stopwatch;
  late Timer _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (mounted) setState(() {});
    });
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer.cancel();
    _stopwatch.stop();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final elapsedSec = (_stopwatch.elapsedMilliseconds / 1000.0);
    // Smooth progress calculation asymptotic towards ~95%
    final progress = (1.0 - exp(-elapsedSec / 4.0)).clamp(0.06, 0.96);

    final cleanPrompt = widget.prompt
        .replaceFirst(RegExp(r'^/image\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^/img\s*', caseSensitive: false), '')
        .trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.86,
          decoration: BoxDecoration(
            color: tokens.interactive,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: tokens.accent.withValues(
                alpha: 0.35 + _pulseController.value * 0.35,
              ),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: tokens.accent.withValues(
                  alpha: 0.12 * _pulseController.value,
                ),
                blurRadius: 16,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Header Row
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: tokens.accent.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          AppIcons.image,
                          size: 14,
                          color: tokens.accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Generating Image…',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      // Live Time Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: tokens.border.withValues(alpha: 0.3),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 12,
                              color: tokens.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${elapsedSec.toStringAsFixed(1)}s',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Center Art Placeholder Skeleton
                Container(
                  height: 130,
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: tokens.border.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: tokens.border.withValues(alpha: 0.25),
                      width: 0.6,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulsing Glow Center Orb
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: tokens.accent.withValues(
                                alpha: 0.2 + _pulseController.value * 0.25,
                              ),
                              blurRadius: 30,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 26,
                            color: tokens.accent.withValues(
                              alpha: 0.8 + _pulseController.value * 0.2,
                            ),
                          ),
                          if (cleanPrompt.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                '"$cleanPrompt"',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: tokens.textSecondary,
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Bottom Progress Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Smooth Filling Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: tokens.border.withValues(
                            alpha: 0.25,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            tokens.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Synthesizing diffusion steps…',
                            style: TextStyle(
                              color: tokens.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: TextStyle(
                              color: tokens.accent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

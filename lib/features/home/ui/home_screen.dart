import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../core/db/app_database.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../chat/application/chat_controller.dart';
import '../../chat/ui/widgets/execution_mode_menu.dart';
import '../../conversations/application/conversations_controller.dart';
import '../../local_models/data/local_model_store.dart';
import '../../providers/application/providers_controller.dart';
import '../../telegram/telegram_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.onOpenActivity});

  final VoidCallback onOpenActivity;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _commandController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _commandController.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _commandController
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  Future<void> _submit(bool ready, {required bool useLocal}) async {
    final command = _commandController.text.trim();
    if (!ready || command.isEmpty) return;

    _commandController.clear();
    FocusScope.of(context).unfocus();
    final chat = ref.read(chatControllerProvider.notifier);
    if (useLocal) chat.setChatMode(ChatMode.local);
    final request = chat.sendMessage(text: command);
    widget.onOpenActivity();
    await request;
  }

  void _openConversation(String id) {
    ref.read(currentConversationIdProvider.notifier).state = id;
    widget.onOpenActivity();
  }

  @override
  Widget build(BuildContext context) {
    final providerState = ref.watch(providerConfigsProvider);
    final providers = providerState.valueOrNull ?? const [];
    final chatState = ref.watch(chatControllerProvider);
    final telegram = ref.watch(telegramServiceProvider);
    final localModel = ref.watch(localModelStoreProvider).activeModel;
    final localReady = localModel?.isLoadedInRam ?? false;
    final ready = providers.isNotEmpty || chatState.demoMode || localReady;
    final useLocal = providers.isEmpty && localReady;
    final canSubmit =
        ready &&
        !chatState.isGenerating &&
        _commandController.text.trim().isNotEmpty;

    final inference = providerState.isLoading
        ? const _Readiness(
            label: 'Checking',
            status: AppStatus.neutral,
            detail: 'Checking your AI connection.',
          )
        : localReady
        ? _Readiness(
            label: 'On device',
            status: AppStatus.success,
            detail: '${localModel!.name} is ready on this device.',
          )
        : providers.isNotEmpty
        ? _Readiness(
            label: 'Connected',
            status: AppStatus.success,
            detail: '${providers.first.name} can handle new requests.',
          )
        : chatState.demoMode
        ? const _Readiness(
            label: 'Demo',
            status: AppStatus.info,
            detail: 'Demo answers are available without an account.',
          )
        : const _Readiness(
            label: 'Set up',
            status: AppStatus.warning,
            detail: 'Connect an AI service before starting your first request.',
          );

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth >= 720 ? 48.0 : 20.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 40),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HomeIdentity(
                        running: chatState.isGenerating,
                        ready: ready,
                        checking: providerState.isLoading,
                      ),
                      if (chatState.isGenerating) ...[
                        const SizedBox(height: AstryxTokens.space6),
                        _RunningBanner(
                          status: chatState.status,
                          onView: widget.onOpenActivity,
                          onStop: () => ref
                              .read(chatControllerProvider.notifier)
                              .stopGeneration(),
                        ),
                      ],
                      const SizedBox(height: AstryxTokens.space10),
                      Text(
                        'What would you like done?',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: AstryxTokens.space2),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Text(
                          'Start with the outcome. Nous will show any permission or approval before it acts.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: context.astryx.textSecondary),
                        ),
                      ),
                      const SizedBox(height: AstryxTokens.space6),
                      _CommandComposer(
                        controller: _commandController,
                        ready: ready,
                        running: chatState.isGenerating,
                        canSubmit: canSubmit,
                        onSubmit: () => _submit(ready, useLocal: useLocal),
                        onSetup: () =>
                            context.push(AppRoutes.settingsProviders),
                      ),
                      const SizedBox(height: AstryxTokens.space3),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                            color: context.astryx.textSecondary,
                          ),
                          const SizedBox(width: AstryxTokens.space2),
                          Expanded(
                            child: Text(
                              'You stay in control. Sensitive actions always pause for approval.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: context.astryx.textSecondary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AstryxTokens.space10),
                      _HomeDetails(
                        wide: constraints.maxWidth >= 760,
                        inference: inference,
                        telegram: telegram,
                        conversations:
                            ref.watch(conversationsProvider).valueOrNull ??
                            const [],
                        onOpenConversation: _openConversation,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeIdentity extends StatelessWidget {
  const _HomeIdentity({
    required this.running,
    required this.ready,
    required this.checking,
  });

  final bool running;
  final bool ready;
  final bool checking;

  @override
  Widget build(BuildContext context) {
    final (label, status) = running
        ? ('Working', AppStatus.info)
        : checking
        ? ('Checking setup', AppStatus.neutral)
        : ready
        ? ('Ready', AppStatus.success)
        : ('Setup needed', AppStatus.warning);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runAlignment: WrapAlignment.center,
      spacing: AstryxTokens.space4,
      runSpacing: AstryxTokens.space2,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 36),
            const SizedBox(width: AstryxTokens.space3),
            Text('Nous', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        StatusPill(label: label, status: status),
      ],
    );
  }
}

class _CommandComposer extends StatelessWidget {
  const _CommandComposer({
    required this.controller,
    required this.ready,
    required this.running,
    required this.canSubmit,
    required this.onSubmit,
    required this.onSetup,
  });

  final TextEditingController controller;
  final bool ready;
  final bool running;
  final bool canSubmit;
  final VoidCallback onSubmit;
  final VoidCallback onSetup;

  @override
  Widget build(BuildContext context) {
    final action = AppButton(
      label: running
          ? 'Working…'
          : ready
          ? 'Start'
          : 'Connect AI service',
      icon: running
          ? Icons.hourglass_top_rounded
          : ready
          ? Icons.arrow_upward_rounded
          : Icons.add_link_rounded,
      onPressed: running
          ? null
          : (ready ? (canSubmit ? onSubmit : null) : onSetup),
    );

    return AppSurface(
      padding: EdgeInsets.zero,
      border: Border.all(color: context.astryx.borderEmphasized),
      child: Column(
        children: [
          TextField(
            controller: controller,
            enabled: !running,
            minLines: 3,
            maxLines: 6,
            textInputAction: TextInputAction.newline,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: const InputDecoration(
              hintText: 'For example, summarize my notes for tomorrow',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.fromLTRB(20, 20, 20, 16),
            ),
          ),
          Divider(height: 1, color: context.astryx.border),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 460) {
                return Padding(
                  padding: const EdgeInsets.all(AstryxTokens.space2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: ExecutionModeMenu(),
                      ),
                      const SizedBox(height: AstryxTokens.space2),
                      action,
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  children: [const ExecutionModeMenu(), const Spacer(), action],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RunningBanner extends StatelessWidget {
  const _RunningBanner({
    required this.status,
    required this.onView,
    required this.onStop,
  });

  final String? status;
  final VoidCallback onView;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      color: context.astryx.infoMuted,
      border: Border.all(color: context.astryx.info.withValues(alpha: .45)),
      child: Wrap(
        spacing: AstryxTokens.space3,
        runSpacing: AstryxTokens.space3,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Row(
              children: [
                Icon(Icons.sync_rounded, color: context.astryx.textInfo),
                const SizedBox(width: AstryxTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nous is working',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AstryxTokens.space1),
                      Text(
                        status ?? 'Preparing the next step…',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.astryx.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onView, child: const Text('View progress')),
          AppButton(
            label: 'Stop now',
            icon: Icons.stop_rounded,
            onPressed: onStop,
            variant: AppButtonVariant.danger,
          ),
        ],
      ),
    );
  }
}

class _HomeDetails extends StatelessWidget {
  const _HomeDetails({
    required this.wide,
    required this.inference,
    required this.telegram,
    required this.conversations,
    required this.onOpenConversation,
  });

  final bool wide;
  final _Readiness inference;
  final TelegramServiceState telegram;
  final List<Conversation> conversations;
  final ValueChanged<String> onOpenConversation;

  @override
  Widget build(BuildContext context) {
    final connections = _Connections(inference: inference, telegram: telegram);
    final recent = _RecentWork(
      conversations: conversations,
      onOpenConversation: onOpenConversation,
    );

    if (!wide) {
      return Column(
        children: [
          connections,
          const SizedBox(height: AstryxTokens.space8),
          recent,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 6, child: connections),
        const SizedBox(width: AstryxTokens.space6),
        Expanded(flex: 4, child: recent),
      ],
    );
  }
}

class _Connections extends StatelessWidget {
  const _Connections({required this.inference, required this.telegram});

  final _Readiness inference;
  final TelegramServiceState telegram;

  @override
  Widget build(BuildContext context) {
    final telegramReadiness = switch (telegram.status) {
      TelegramBridgeStatus.polling => _Readiness(
        label: 'Connected',
        status: AppStatus.success,
        detail: telegram.botName == null
            ? 'Remote requests are available.'
            : '${telegram.botName} can receive remote requests.',
      ),
      TelegramBridgeStatus.error => _Readiness(
        label: 'Needs attention',
        status: AppStatus.error,
        detail: telegram.lastError ?? 'Telegram could not connect.',
      ),
      TelegramBridgeStatus.disabled => const _Readiness(
        label: 'Optional',
        status: AppStatus.neutral,
        detail: 'Connect Telegram if you want to send requests remotely.',
      ),
    };

    return AppSection(
      title: 'Connections',
      description:
          'Only an AI service is needed to begin. Device and remote controls are optional.',
      child: AppSurface(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _ReadinessRow(
              icon: Icons.cloud_outlined,
              title: 'AI service',
              readiness: inference,
              onTap: () => context.push(AppRoutes.settingsProviders),
            ),
            const Divider(height: 1),
            _ReadinessRow(
              icon: Icons.send_outlined,
              title: 'Remote access',
              readiness: telegramReadiness,
              onTap: () => context.push(AppRoutes.settingsTelegram),
            ),
            const Divider(height: 1),
            const _ReadinessRow(
              icon: Icons.touch_app_outlined,
              title: 'Control apps',
              readiness: _Readiness(
                label: 'Coming later',
                status: AppStatus.neutral,
                detail: 'Android app control is not available in this build.',
              ),
            ),
            const Divider(height: 1),
            const _ReadinessRow(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Power mode',
              readiness: _Readiness(
                label: 'Coming later',
                status: AppStatus.neutral,
                detail:
                    'Advanced device control is not available in this build.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({
    required this.icon,
    required this.title,
    required this.readiness,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final _Readiness readiness;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$title, ${readiness.label}. ${readiness.detail}',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AstryxTokens.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: context.astryx.textSecondary),
              const SizedBox(width: AstryxTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AstryxTokens.space1),
                    Text(
                      readiness.detail,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.astryx.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AstryxTokens.space2),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: StatusPill(
                        label: readiness.label,
                        status: readiness.status,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: AstryxTokens.space2),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.astryx.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentWork extends StatelessWidget {
  const _RecentWork({
    required this.conversations,
    required this.onOpenConversation,
  });

  final List<Conversation> conversations;
  final ValueChanged<String> onOpenConversation;

  @override
  Widget build(BuildContext context) {
    final recent = conversations.take(3).toList();
    return AppSection(
      title: 'Recent work',
      description: 'Continue where you left off.',
      child: AppSurface(
        padding: recent.isEmpty ? const EdgeInsets.all(20) : EdgeInsets.zero,
        child: recent.isEmpty
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.history_rounded,
                    color: context.astryx.textSecondary,
                  ),
                  const SizedBox(height: AstryxTokens.space3),
                  Text(
                    'Nothing here yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AstryxTokens.space1),
                  Text(
                    'Your requests and results will appear here after you start.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.astryx.textSecondary,
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  for (var index = 0; index < recent.length; index++) ...[
                    _RecentWorkRow(
                      title: recent[index].title,
                      source: recent[index].source,
                      onTap: () => onOpenConversation(recent[index].id),
                    ),
                    if (index != recent.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
      ),
    );
  }
}

class _RecentWorkRow extends StatelessWidget {
  const _RecentWorkRow({
    required this.title,
    required this.source,
    required this.onTap,
  });

  final String title;
  final String source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AstryxTokens.space4,
            vertical: AstryxTokens.space3,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AstryxTokens.space1),
                    Text(
                      source == 'telegram'
                          ? 'From Telegram'
                          : 'From this device',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.astryx.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AstryxTokens.space2),
              Icon(
                Icons.chevron_right_rounded,
                color: context.astryx.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Readiness {
  const _Readiness({
    required this.label,
    required this.status,
    required this.detail,
  });

  final String label;
  final AppStatus status;
  final String detail;
}

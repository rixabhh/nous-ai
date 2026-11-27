import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../chat/application/chat_controller.dart';
import '../../chat/ui/widgets/execution_mode_menu.dart';
import '../../providers/application/providers_controller.dart';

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

  Future<void> _submit(bool enabled) async {
    final command = _commandController.text.trim();
    if (!enabled || command.isEmpty) return;

    _commandController.clear();
    FocusScope.of(context).unfocus();
    final request = ref
        .read(chatControllerProvider.notifier)
        .sendMessage(text: command);
    widget.onOpenActivity();
    await request;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final providerState = ref.watch(providerConfigsProvider);
    final configs = providerState.valueOrNull ?? const [];
    final chatState = ref.watch(chatControllerProvider);
    final inputEnabled =
        configs.isNotEmpty || chatState.demoMode || chatState.localMode;
    final canSubmit = inputEnabled && _commandController.text.trim().isNotEmpty;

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
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const AppLogo(size: 36),
                          const SizedBox(width: AstryxTokens.space3),
                          Expanded(
                            child: Text(
                              'Nous',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          if (providerState.isLoading)
                            const StatusPill(
                              label: 'Checking setup',
                              status: AppStatus.neutral,
                            )
                          else if (inputEnabled)
                            const StatusPill(
                              label: 'Provider ready',
                              status: AppStatus.success,
                            )
                          else
                            const StatusPill(
                              label: 'Setup needed',
                              status: AppStatus.warning,
                            ),
                        ],
                      ),
                      const SizedBox(height: AstryxTokens.space10),
                      Text(
                        'What should Nous do?',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: AstryxTokens.space2),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: Text(
                          'Give it a task, ask a question, or hand work to the agent. You can inspect every result in Activity.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: tokens.textSecondary),
                        ),
                      ),
                      const SizedBox(height: AstryxTokens.space6),
                      AppSurface(
                        padding: EdgeInsets.zero,
                        border: Border.all(color: tokens.borderEmphasized),
                        child: Column(
                          children: [
                            TextField(
                              controller: _commandController,
                              enabled: inputEnabled,
                              minLines: 3,
                              maxLines: 6,
                              autofocus: false,
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: InputDecoration(
                                hintText: inputEnabled
                                    ? 'Describe the outcome you want…'
                                    : 'Add an AI provider to run a command',
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.fromLTRB(
                                  20,
                                  20,
                                  20,
                                  16,
                                ),
                              ),
                            ),
                            Divider(height: 1, color: tokens.border),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                              child: Row(
                                children: [
                                  const ExecutionModeMenu(),
                                  const Spacer(),
                                  IconButton.filled(
                                    tooltip: 'Run command',
                                    onPressed: canSubmit
                                        ? () => _submit(inputEnabled)
                                        : null,
                                    icon: const Icon(
                                      Icons.arrow_upward_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AstryxTokens.space5),
                      if (!providerState.isLoading && !inputEnabled)
                        AppSurface(
                          color: tokens.warningMuted,
                          border: Border.all(
                            color: tokens.textWarning.withValues(alpha: .45),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: tokens.textWarning,
                              ),
                              const SizedBox(width: AstryxTokens.space3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Connect a provider to begin',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: tokens.textWarning),
                                    ),
                                    const SizedBox(height: AstryxTokens.space1),
                                    Text(
                                      'API keys stay in secure storage. Local mode remains available after a compatible model is loaded.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: tokens.textWarning),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AstryxTokens.space3),
                              TextButton(
                                onPressed: () =>
                                    context.push(AppRoutes.settingsProviders),
                                child: const Text('Set up'),
                              ),
                            ],
                          ),
                        )
                      else if (inputEnabled)
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                              color: tokens.textSecondary,
                            ),
                            const SizedBox(width: AstryxTokens.space2),
                            Expanded(
                              child: Text(
                                'Sensitive actions still require confirmation.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: tokens.textSecondary),
                              ),
                            ),
                          ],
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

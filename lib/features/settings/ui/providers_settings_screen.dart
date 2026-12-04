import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../core/db/app_database.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../providers/application/providers_controller.dart';
import '../../providers/domain/provider_types.dart';

class ProvidersSettingsScreen extends ConsumerStatefulWidget {
  const ProvidersSettingsScreen({super.key});

  @override
  ConsumerState<ProvidersSettingsScreen> createState() =>
      _ProvidersSettingsScreenState();
}

class _ProvidersSettingsScreenState
    extends ConsumerState<ProvidersSettingsScreen> {
  Timer? _clock;
  DateTime _now = DateTime.now();
  final Set<String> _testing = {};

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _delete(ProviderConfig config) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this service?'),
        content: Text(
          '${config.name} will no longer be available to new requests. Your conversations will remain on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep service'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(providerActionsProvider).deleteProvider(config.id);
    }
  }

  Future<void> _test(ProviderConfig config) async {
    setState(() => _testing.add(config.id));
    final error = await ref.read(providerActionsProvider).testSaved(config.id);
    if (!mounted) return;
    setState(() => _testing.remove(config.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? '${config.name} is connected and ready to use.'),
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That change could not be saved. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final configs = ref.watch(providerConfigsProvider);

    return AppSettingsPage(
      title: 'AI services',
      description:
          'Nous tries the first ready service, then moves down the list automatically if it cannot answer.',
      children: [
        switch (configs) {
          AsyncLoading() => const AppSurface(
            child: Center(child: CircularProgressIndicator()),
          ),
          AsyncError() => AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Services could not be loaded',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  'Return to Settings and open this page again.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space4),
                AppButton(
                  label: 'Try again',
                  variant: AppButtonVariant.outlined,
                  onPressed: () => ref.invalidate(providerConfigsProvider),
                ),
              ],
            ),
          ),
          AsyncData(:final value) when value.isEmpty => _EmptyProviders(
            onConnect: () => context.push(AppRoutes.settingsProviderEdit),
          ),
          AsyncData(:final value) => _buildProviderStack(value),
          _ => const AppSurface(
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }

  Widget _buildProviderStack(List<ProviderConfig> configs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSurface(
          color: context.astryx.infoMuted,
          border: Border.all(color: context.astryx.info.withValues(alpha: 0.4)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.route_outlined, color: context.astryx.textInfo),
              const SizedBox(width: AstryxTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your automatic backup order',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: context.astryx.textInfo,
                      ),
                    ),
                    const SizedBox(height: AstryxTokens.space1),
                    Text(
                      'Drag services into order. Paused, cooling, or incompatible services are skipped safely.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.astryx.textInfo,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AstryxTokens.space4),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: configs.length,
          onReorderItem: (oldIndex, newIndex) => _run(
            () => ref
                .read(providerActionsProvider)
                .moveProvider(oldIndex, newIndex),
          ),
          itemBuilder: (context, index) {
            final config = configs[index];
            return Padding(
              key: ValueKey(config.id),
              padding: const EdgeInsets.only(bottom: AstryxTokens.space3),
              child: _ProviderCard(
                config: config,
                index: index,
                count: configs.length,
                now: _now,
                testing: _testing.contains(config.id),
                onEdit: () => context.push(
                  AppRoutes.settingsProviderEdit,
                  extra: config.id,
                ),
                onTest: () => _test(config),
                onAction: (action) => _handleAction(action, config, index),
              ),
            );
          },
        ),
        const SizedBox(height: AstryxTokens.space3),
        AppButton(
          label: 'Connect another service',
          icon: Icons.add_rounded,
          expanded: true,
          onPressed: () => context.push(AppRoutes.settingsProviderEdit),
        ),
      ],
    );
  }

  Future<void> _handleAction(
    _ProviderAction action,
    ProviderConfig config,
    int index,
  ) async {
    final actions = ref.read(providerActionsProvider);
    switch (action) {
      case _ProviderAction.moveUp:
        await _run(() => actions.moveProvider(index, index - 1));
      case _ProviderAction.moveDown:
        await _run(() => actions.moveProvider(index, index + 1));
      case _ProviderAction.makePrimary:
        await _run(() => actions.setDefault(config.id));
      case _ProviderAction.pause:
        await _run(() => actions.setEnabled(config.id, false));
      case _ProviderAction.resume:
        await _run(() => actions.setEnabled(config.id, true));
      case _ProviderAction.retryNow:
        await _run(() => actions.retryNow(config.id));
      case _ProviderAction.remove:
        await _delete(config);
    }
  }
}

class _EmptyProviders extends StatelessWidget {
  const _EmptyProviders({required this.onConnect});

  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 28,
            color: context.astryx.textSecondary,
          ),
          const SizedBox(height: AstryxTokens.space4),
          Text(
            'Connect your first service',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AstryxTokens.space2),
          Text(
            'Use a hosted service for the easiest start, or connect a compatible service you already run.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.astryx.textSecondary,
            ),
          ),
          const SizedBox(height: AstryxTokens.space6),
          AppButton(
            label: 'Connect a service',
            icon: Icons.add_rounded,
            onPressed: onConnect,
          ),
        ],
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.config,
    required this.index,
    required this.count,
    required this.now,
    required this.testing,
    required this.onEdit,
    required this.onTest,
    required this.onAction,
  });

  final ProviderConfig config;
  final int index;
  final int count;
  final DateTime now;
  final bool testing;
  final VoidCallback onEdit;
  final VoidCallback onTest;
  final ValueChanged<_ProviderAction> onAction;

  @override
  Widget build(BuildContext context) {
    final type = ProviderTypeX.tryFromId(config.type);
    final hasRequiredKey = type?.keyOptional == true || config.hasKey;
    final nowEpoch = now.millisecondsSinceEpoch ~/ 1000;
    final cooling = config.cooldownUntilEpoch > nowEpoch;
    final (label, status) = !config.isEnabled
        ? ('Paused', AppStatus.neutral)
        : !hasRequiredKey
        ? ('Add API key', AppStatus.error)
        : cooling
        ? (
            _cooldownLabel(config.cooldownUntilEpoch - nowEpoch),
            AppStatus.warning,
          )
        : ('Ready', AppStatus.success);
    final capabilityText = [
      if (config.supportsVision) 'Images',
      if (config.supportsJsonSchema) 'Actions',
      _contextLabel(config.maxContextTokens),
    ].join(' · ');

    return AppSurface(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      border: Border.all(
        color: index == 0
            ? context.astryx.borderEmphasized
            : context.astryx.border,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReorderableDelayedDragStartListener(
                index: index,
                child: Semantics(
                  label: 'Drag ${config.name} to change its backup order',
                  button: true,
                  child: const SizedBox(
                    width: AstryxTokens.minimumTapTarget,
                    height: AstryxTokens.minimumTapTarget,
                    child: Icon(Icons.drag_handle_rounded),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AstryxTokens.space1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        config.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AstryxTokens.space1),
                      Text(
                        config.defaultModel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.astryx.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<_ProviderAction>(
                tooltip: 'More options for ${config.name}',
                onSelected: onAction,
                itemBuilder: (context) => [
                  if (index > 0)
                    const PopupMenuItem(
                      value: _ProviderAction.makePrimary,
                      child: Text('Make primary'),
                    ),
                  if (index > 0)
                    const PopupMenuItem(
                      value: _ProviderAction.moveUp,
                      child: Text('Move up'),
                    ),
                  if (index < count - 1)
                    const PopupMenuItem(
                      value: _ProviderAction.moveDown,
                      child: Text('Move down'),
                    ),
                  PopupMenuItem(
                    value: config.isEnabled
                        ? _ProviderAction.pause
                        : _ProviderAction.resume,
                    child: Text(
                      config.isEnabled ? 'Pause service' : 'Resume service',
                    ),
                  ),
                  if (cooling)
                    const PopupMenuItem(
                      value: _ProviderAction.retryNow,
                      child: Text('Retry now'),
                    ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: _ProviderAction.remove,
                    child: Text('Remove service'),
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 8, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AstryxTokens.space2,
                  runSpacing: AstryxTokens.space2,
                  children: [
                    if (index == 0)
                      const StatusPill(
                        label: 'Primary',
                        status: AppStatus.info,
                        icon: Icons.looks_one_outlined,
                      ),
                    StatusPill(label: label, status: status),
                  ],
                ),
                const SizedBox(height: AstryxTokens.space3),
                Text(
                  capabilityText,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space2),
                Wrap(
                  spacing: AstryxTokens.space2,
                  children: [
                    TextButton.icon(
                      onPressed: testing ? null : onTest,
                      icon: testing
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering_rounded),
                      label: Text(testing ? 'Testing…' : 'Test'),
                    ),
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _cooldownLabel(int seconds) {
    if (seconds < 60) return 'Retry in ${seconds}s';
    if (seconds < 3600) return 'Retry in ${(seconds / 60).ceil()}m';
    return 'Retry in ${(seconds / 3600).ceil()}h';
  }

  static String _contextLabel(int tokens) {
    if (tokens >= 1000000) {
      return '${(tokens / 1000000).toStringAsFixed(0)}M context';
    }
    return '${(tokens / 1024).round()}K context';
  }
}

enum _ProviderAction {
  moveUp,
  moveDown,
  makePrimary,
  pause,
  resume,
  retryNow,
  remove,
}

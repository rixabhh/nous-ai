import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../providers/application/providers_controller.dart';
import '../../providers/domain/provider_types.dart';

class ProvidersSettingsScreen extends ConsumerWidget {
  const ProvidersSettingsScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this service?'),
        content: Text(
          '$name will no longer be available to new requests. Your conversations will remain on this device.',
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
      await ref.read(providerActionsProvider).deleteProvider(id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configs = ref.watch(providerConfigsProvider).valueOrNull ?? const [];

    return AppSettingsPage(
      title: 'AI services',
      description:
          'Connect the service that powers requests. Nous stores service keys in secure device storage.',
      children: [
        if (configs.isEmpty)
          AppSurface(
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
                  'You can use a hosted service for the easiest start or connect a compatible service you already run.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space6),
                AppButton(
                  label: 'Connect a service',
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(AppRoutes.settingsProviderEdit),
                ),
              ],
            ),
          )
        else ...[
          AppSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < configs.length; index++) ...[
                  Builder(
                    builder: (context) {
                      final type = ProviderTypeX.tryFromId(configs[index].type);
                      final isReady =
                          configs[index].isEnabled &&
                          (type?.keyOptional == true || configs[index].hasKey);
                      return ListTile(
                        minTileHeight: 76,
                        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                        leading: Icon(
                          isReady
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_off_outlined,
                          color: isReady
                              ? context.astryx.textSuccess
                              : context.astryx.textSecondary,
                        ),
                        title: Wrap(
                          spacing: AstryxTokens.space2,
                          runSpacing: AstryxTokens.space1,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(configs[index].name),
                            if (configs[index].isDefault)
                              const StatusPill(
                                label: 'Used by default',
                                status: AppStatus.info,
                              ),
                          ],
                        ),
                        subtitle: Text(
                          configs[index].defaultModel.isEmpty
                              ? 'Service chooses the model'
                              : configs[index].defaultModel,
                        ),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'More options for ${configs[index].name}',
                          onSelected: (value) async {
                            if (value == 'edit') {
                              context.push(
                                AppRoutes.settingsProviderEdit,
                                extra: configs[index].id,
                              );
                            } else if (value == 'default') {
                              await ref
                                  .read(providerActionsProvider)
                                  .setDefault(configs[index].id);
                            } else if (value == 'delete') {
                              await _delete(
                                context,
                                ref,
                                configs[index].id,
                                configs[index].name,
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            if (!configs[index].isDefault)
                              const PopupMenuItem(
                                value: 'default',
                                child: Text('Use by default'),
                              ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Remove service'),
                            ),
                          ],
                        ),
                        onTap: () => context.push(
                          AppRoutes.settingsProviderEdit,
                          extra: configs[index].id,
                        ),
                      );
                    },
                  ),
                  if (index != configs.length - 1)
                    Divider(
                      height: 1,
                      indent: 56,
                      color: context.astryx.border,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AstryxTokens.space6),
          AppButton(
            label: 'Connect another service',
            icon: Icons.add_rounded,
            expanded: true,
            onPressed: () => context.push(AppRoutes.settingsProviderEdit),
          ),
        ],
      ],
    );
  }
}

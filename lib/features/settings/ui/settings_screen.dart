import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../features/local_models/data/local_model_store.dart';
import '../../../features/providers/application/providers_controller.dart';
import '../../../features/telegram/telegram_service.dart';
import '../../../shared/widgets/app_page_header.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_surface.dart';
import 'personas_sheet.dart';

/// Settings organized by the job a person is trying to complete.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  Future<void> _openProject(BuildContext context) async {
    final uri = Uri.parse('https://github.com/rixabhh/nous-ai');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The project page could not be opened.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerConfigs =
        ref.watch(providerConfigsProvider).valueOrNull ?? const [];
    final localModels = ref.watch(localModelStoreProvider);
    final telegram = ref.watch(telegramServiceProvider);
    final loadedModels = localModels.models.where(
      (model) => model.isLoadedInRam,
    );
    final addedModels = localModels.models.where((model) => model.isDownloaded);

    final providerSummary = providerConfigs.isEmpty
        ? 'Not connected'
        : providerConfigs.length == 1
        ? '${providerConfigs.first.name} is ready'
        : '${providerConfigs.length} services connected';
    final localSummary = addedModels.isEmpty
        ? 'No model files added'
        : loadedModels.isNotEmpty
        ? '${loadedModels.first.name} is active'
        : '${addedModels.length} model${addedModels.length == 1 ? '' : 's'} added';
    final remoteSummary = switch (telegram.status) {
      TelegramBridgeStatus.polling =>
        telegram.botName == null
            ? 'Connected'
            : '${telegram.botName} is connected',
      TelegramBridgeStatus.error => 'Needs attention',
      TelegramBridgeStatus.disabled => 'Off',
    };

    return Scaffold(
      appBar: embedded ? null : AppBar(title: const Text('Settings')),
      body: SafeArea(
        top: embedded,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
              children: [
                const AppPageHeader(
                  title: 'Settings',
                  description:
                      'Set up the essentials first. Detailed controls stay available when you need them.',
                ),
                const SizedBox(height: AstryxTokens.space8),
                AppSection(
                  title: 'Get connected',
                  description: 'Choose where Nous works and how you reach it.',
                  child: _SettingsGroup(
                    children: [
                      _SettingsRow(
                        icon: Icons.cloud_outlined,
                        title: 'Connect an AI service',
                        subtitle: providerSummary,
                        onTap: () => context.push(AppRoutes.settingsProviders),
                      ),
                      _SettingsRow(
                        icon: Icons.phone_android_outlined,
                        title: 'Run on this device',
                        subtitle: localSummary,
                        onTap: () =>
                            context.push(AppRoutes.settingsLocalModels),
                      ),
                      _SettingsRow(
                        icon: Icons.send_outlined,
                        title: 'Remote access',
                        subtitle: remoteSummary,
                        onTap: () => context.push(AppRoutes.settingsTelegram),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AstryxTokens.space8),
                AppSection(
                  title: 'Make Nous yours',
                  description:
                      'Shape how work is handled without changing the common path.',
                  child: _SettingsGroup(
                    children: [
                      _SettingsRow(
                        icon: Icons.tune_rounded,
                        title: 'Instructions',
                        subtitle: 'Choose or create a working style',
                        onTap: () => PersonasSheet.show(context),
                      ),
                      _SettingsRow(
                        icon: Icons.bookmark_border_rounded,
                        title: 'What Nous remembers',
                        subtitle: 'Review the information used across requests',
                        onTap: () =>
                            context.push(AppRoutes.settingsMemoryEvolution),
                      ),
                      _SettingsRow(
                        icon: Icons.folder_outlined,
                        title: 'Control and permissions',
                        subtitle: 'Choose approval mode and allowed folders',
                        onTap: () => context.push(AppRoutes.settingsStorage),
                      ),
                      _SettingsRow(
                        icon: Icons.schedule_outlined,
                        title: 'Schedules',
                        subtitle: 'Manage recurring work and reminders',
                        onTap: () => context.push(AppRoutes.settingsTasks),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AstryxTokens.space8),
                const _AppearanceSection(),
                const SizedBox(height: AstryxTokens.space8),
                AppSection(
                  title: 'Advanced',
                  description:
                      'Optional controls for custom connections and model behavior.',
                  child: AppSurface(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: AstryxTokens.space4,
                        vertical: AstryxTokens.space1,
                      ),
                      childrenPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.settings_suggest_outlined),
                      title: const Text('Show advanced controls'),
                      subtitle: const Text('Connections, context, and tools'),
                      children: [
                        Divider(height: 1, color: context.astryx.border),
                        _SettingsRow(
                          icon: Icons.hub_outlined,
                          title: 'Connections',
                          subtitle: 'Add compatible tool servers',
                          onTap: () => context.push(AppRoutes.settingsMcp),
                        ),
                        _SettingsRow(
                          icon: Icons.tune_rounded,
                          title: 'Model controls',
                          subtitle: 'Response length, creativity, and prompts',
                          onTap: () => context.push(AppRoutes.settingsModels),
                        ),
                        _SettingsRow(
                          icon: Icons.data_object_rounded,
                          title: 'Context limits',
                          subtitle: 'Control how much conversation is retained',
                          onTap: () => context.push(AppRoutes.settingsMemory),
                        ),
                        _SettingsRow(
                          icon: Icons.handyman_outlined,
                          title: 'Tools and capabilities',
                          subtitle: 'Choose what Nous may use',
                          onTap: () => context.push(AppRoutes.settingsTools),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AstryxTokens.space8),
                AppSection(
                  title: 'App',
                  child: _SettingsGroup(
                    children: [
                      _SettingsRow(
                        icon: Icons.info_outline_rounded,
                        title: 'Data and about',
                        subtitle: 'Export data, view version, or reset the app',
                        onTap: () => context.push(AppRoutes.settingsAbout),
                      ),
                      _SettingsRow(
                        icon: Icons.code_rounded,
                        title: 'Open-source project',
                        subtitle: 'View Nous on GitHub',
                        onTap: () => _openProject(context),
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

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return AppSection(
      title: 'Appearance',
      description: 'Use your device setting or choose a fixed theme.',
      child: AppSurface(
        child: SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('System')),
            ButtonSegment(value: ThemeMode.light, label: Text('Light')),
            ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
          ],
          selected: {mode},
          onSelectionChanged: (selection) =>
              ref.read(themeModeProvider.notifier).setMode(selection.first),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<_SettingsRow> children;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            children[index],
            if (index != children.length - 1)
              Divider(height: 1, indent: 68, color: context.astryx.border),
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: ListTile(
        minTileHeight: 68,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AstryxTokens.space4,
          vertical: AstryxTokens.space1,
        ),
        leading: SizedBox(
          width: 36,
          height: 36,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.astryx.interactive,
              borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
            ),
            child: Icon(icon, size: 20, color: context.astryx.textSecondary),
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: context.astryx.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }
}

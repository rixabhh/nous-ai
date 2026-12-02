import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../agent/data/markdown_memory_store.dart';

enum _MemorySection { preferences, knowledge, behavior }

class MemoryEvolutionScreen extends ConsumerStatefulWidget {
  const MemoryEvolutionScreen({super.key});

  @override
  ConsumerState<MemoryEvolutionScreen> createState() =>
      _MemoryEvolutionScreenState();
}

class _MemoryEvolutionScreenState extends ConsumerState<MemoryEvolutionScreen> {
  late final TextEditingController _preferencesController;
  late final TextEditingController _knowledgeController;
  late final TextEditingController _behaviorController;
  _MemorySection _section = _MemorySection.preferences;

  @override
  void initState() {
    super.initState();
    final memory = ref.read(markdownMemoryProvider);
    _preferencesController = TextEditingController(text: memory.userProfile);
    _knowledgeController = TextEditingController(text: memory.memoryBase);
    _behaviorController = TextEditingController(text: memory.agentSoul);
  }

  @override
  void dispose() {
    _preferencesController.dispose();
    _knowledgeController.dispose();
    _behaviorController.dispose();
    super.dispose();
  }

  TextEditingController get _activeController => switch (_section) {
    _MemorySection.preferences => _preferencesController,
    _MemorySection.knowledge => _knowledgeController,
    _MemorySection.behavior => _behaviorController,
  };

  Future<void> _save() async {
    final notifier = ref.read(markdownMemoryProvider.notifier);
    switch (_section) {
      case _MemorySection.preferences:
        await notifier.updateUserProfile(_preferencesController.text);
      case _MemorySection.knowledge:
        await notifier.updateMemoryBase(_knowledgeController.text);
      case _MemorySection.behavior:
        await notifier.updateAgentSoul(_behaviorController.text);
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Saved memory changes.')));
    }
  }

  Future<void> _reset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset saved memory?'),
        content: const Text(
          'This replaces preferences, remembered context, and behavior notes with clean defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep memory'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(markdownMemoryProvider.notifier).resetToDefaults();
    final updated = ref.read(markdownMemoryProvider);
    _preferencesController.text = updated.userProfile;
    _knowledgeController.text = updated.memoryBase;
    _behaviorController.text = updated.agentSoul;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final memory = ref.watch(markdownMemoryProvider);
    return AppSettingsPage(
      title: 'What Nous remembers',
      description:
          'Review and edit information that may be reused across requests on this device.',
      actions: [
        IconButton(
          tooltip: 'Reset saved memory',
          onPressed: _reset,
          icon: const Icon(Icons.restart_alt_rounded),
        ),
      ],
      children: [
        AppSurface(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            minTileHeight: 76,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AstryxTokens.space4,
              vertical: AstryxTokens.space1,
            ),
            title: const Text('Allow memory updates during requests'),
            subtitle: const Text(
              'Makes memory tools available; your approval rules still apply',
            ),
            value: memory.autoEvolveEnabled,
            onChanged: (value) =>
                ref.read(markdownMemoryProvider.notifier).setAutoEvolve(value),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Saved information',
          description:
              'These are editable Markdown notes stored locally by Nous.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_MemorySection>(
                showSelectedIcon: false,
                expandedInsets: EdgeInsets.zero,
                segments: const [
                  ButtonSegment(
                    value: _MemorySection.preferences,
                    label: Text('Preferences'),
                  ),
                  ButtonSegment(
                    value: _MemorySection.knowledge,
                    label: Text('Context'),
                  ),
                  ButtonSegment(
                    value: _MemorySection.behavior,
                    label: Text('Behavior'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (selection) =>
                    setState(() => _section = selection.first),
              ),
              const SizedBox(height: AstryxTokens.space4),
              AppSurface(
                child: TextField(
                  key: ValueKey(_section),
                  controller: _activeController,
                  minLines: 12,
                  maxLines: 20,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    labelText: switch (_section) {
                      _MemorySection.preferences => 'Your preferences',
                      _MemorySection.knowledge => 'Remembered context',
                      _MemorySection.behavior => 'Nous behavior notes',
                    },
                    alignLabelWithHint: true,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AstryxTokens.space6),
        AppButton(
          label: 'Save this section',
          icon: Icons.save_outlined,
          expanded: true,
          onPressed: _save,
        ),
      ],
    );
  }
}

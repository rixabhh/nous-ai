import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/storage/prefs_provider.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';

class MemorySettingsScreen extends ConsumerStatefulWidget {
  const MemorySettingsScreen({super.key});

  @override
  ConsumerState<MemorySettingsScreen> createState() =>
      _MemorySettingsScreenState();
}

class _MemorySettingsScreenState extends ConsumerState<MemorySettingsScreen> {
  int _recentMessages = 20;
  bool _crossConversationRecall = true;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    _recentMessages = prefs.getInt('memory_context_window') ?? 20;
    _crossConversationRecall = prefs.getBool('memory_enable_rag') ?? true;
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt('memory_context_window', _recentMessages);
    await prefs.setBool('memory_enable_rag', _crossConversationRecall);
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsPage(
      title: 'Context limits',
      description:
          'Control how much earlier information may be included when Nous prepares a response.',
      children: [
        AppSection(
          title: 'Current conversation',
          description: 'More messages provide context but can increase usage.',
          child: AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep up to $_recentMessages recent messages',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AstryxTokens.space3),
                Slider(
                  value: _recentMessages.toDouble(),
                  min: 4,
                  max: 100,
                  divisions: 24,
                  label: '$_recentMessages messages',
                  onChanged: (value) {
                    setState(() => _recentMessages = value.toInt());
                    _save();
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Across conversations',
          child: AppSurface(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              minTileHeight: 76,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AstryxTokens.space4,
                vertical: AstryxTokens.space1,
              ),
              title: const Text('Recall relevant saved information'),
              subtitle: const Text(
                'Use the local memory index to find useful facts from earlier work',
              ),
              value: _crossConversationRecall,
              onChanged: (value) {
                setState(() => _crossConversationRecall = value);
                _save();
              },
            ),
          ),
        ),
      ],
    );
  }
}

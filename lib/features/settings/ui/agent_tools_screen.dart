import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/storage/prefs_provider.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';

class AgentToolsScreen extends ConsumerStatefulWidget {
  const AgentToolsScreen({super.key});

  @override
  ConsumerState<AgentToolsScreen> createState() => _AgentToolsScreenState();
}

class _AgentToolsScreenState extends ConsumerState<AgentToolsScreen> {
  bool _files = true;
  bool _web = true;
  bool _calculator = true;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    _files = prefs.getBool('tool_filesystem') ?? true;
    _web = prefs.getBool('tool_websearch') ?? true;
    _calculator = prefs.getBool('tool_calculator') ?? true;
  }

  Future<void> _set(String key, bool value) =>
      ref.read(sharedPreferencesProvider).setBool(key, value);

  @override
  Widget build(BuildContext context) {
    return AppSettingsPage(
      title: 'Tools and capabilities',
      description:
          'Choose which built-in tools Nous may use. File access still follows the folders and approval rules you set.',
      children: [
        AppSection(
          title: 'Available tools',
          child: AppSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ToolSwitch(
                  icon: Icons.folder_outlined,
                  title: 'Work with files',
                  subtitle: 'Read, create, move, and organize approved files',
                  value: _files,
                  onChanged: (value) {
                    setState(() => _files = value);
                    _set('tool_filesystem', value);
                  },
                ),
                Divider(height: 1, indent: 56, color: context.astryx.border),
                _ToolSwitch(
                  icon: Icons.public_rounded,
                  title: 'Search the web',
                  subtitle:
                      'Look up current information when a request needs it',
                  value: _web,
                  onChanged: (value) {
                    setState(() => _web = value);
                    _set('tool_websearch', value);
                  },
                ),
                Divider(height: 1, indent: 56, color: context.astryx.border),
                _ToolSwitch(
                  icon: Icons.calculate_outlined,
                  title: 'Calculate',
                  subtitle: 'Evaluate basic mathematical expressions',
                  value: _calculator,
                  onChanged: (value) {
                    setState(() => _calculator = value);
                    _set('tool_calculator', value);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ToolSwitch extends StatelessWidget {
  const _ToolSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      minTileHeight: 76,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AstryxTokens.space4,
        vertical: AstryxTokens.space1,
      ),
      secondary: Icon(icon, color: context.astryx.textSecondary),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}

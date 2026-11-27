import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_logo.dart';
import '../../activity/ui/activity_screen.dart';
import '../../conversations/application/conversations_controller.dart';
import '../../home/ui/home_screen.dart';
import '../../settings/ui/settings_screen.dart';
import '../../skills/ui/skills_screen.dart';

/// Adaptive four-workspace shell for the Nous command center.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, this.conversationId});

  final String? conversationId;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.conversationId == null ? 0 : 2;
    _syncConversation();
  }

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversationId != widget.conversationId) {
      if (widget.conversationId != null) _selectedIndex = 2;
      _syncConversation();
    }
  }

  void _syncConversation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(currentConversationIdProvider.notifier).state =
          widget.conversationId;
    });
  }

  void _selectWorkspace(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final pages = [
          HomeScreen(onOpenActivity: () => _selectWorkspace(2)),
          SkillsScreen(onStartTask: () => _selectWorkspace(0)),
          const ActivityScreen(),
          const SettingsScreen(embedded: true),
        ];
        final body = IndexedStack(index: _selectedIndex, children: pages);
        final expanded = constraints.maxWidth >= 720;

        if (expanded) {
          return Scaffold(
            body: Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    selectedIndex: _selectedIndex,
                    labelType: NavigationRailLabelType.all,
                    groupAlignment: -0.7,
                    leading: const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: AppLogo(size: 36),
                    ),
                    onDestinationSelected: _selectWorkspace,
                    destinations: _railDestinations,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectWorkspace,
            destinations: _barDestinations,
          ),
        );
      },
    );
  }
}

const _barDestinations = [
  NavigationDestination(
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home_rounded),
    label: 'Home',
  ),
  NavigationDestination(
    icon: Icon(Icons.bolt_outlined),
    selectedIcon: Icon(Icons.bolt_rounded),
    label: 'Skills',
  ),
  NavigationDestination(
    icon: Icon(Icons.history_outlined),
    selectedIcon: Icon(Icons.history_rounded),
    label: 'Activity',
  ),
  NavigationDestination(
    icon: Icon(Icons.settings_outlined),
    selectedIcon: Icon(Icons.settings_rounded),
    label: 'Settings',
  ),
];

const _railDestinations = [
  NavigationRailDestination(
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home_rounded),
    label: Text('Home'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.bolt_outlined),
    selectedIcon: Icon(Icons.bolt_rounded),
    label: Text('Skills'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.history_outlined),
    selectedIcon: Icon(Icons.history_rounded),
    label: Text('Activity'),
  ),
  NavigationRailDestination(
    icon: Icon(Icons.settings_outlined),
    selectedIcon: Icon(Icons.settings_rounded),
    label: Text('Settings'),
  ),
];

import 'package:flutter/material.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_page_header.dart';
import '../../../shared/widgets/empty_state.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key, required this.onStartTask});

  final VoidCallback onStartTask;

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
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
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppPageHeader(
                        title: 'Skills',
                        description:
                            'Turn successful work into repeatable automations and inspect exactly what each one will do.',
                      ),
                      const SizedBox(height: AstryxTokens.space6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: 0,
                              icon: Icon(Icons.bolt_outlined),
                              label: Text('My skills'),
                            ),
                            ButtonSegment(
                              value: 1,
                              icon: Icon(Icons.public_rounded),
                              label: Text('Community'),
                            ),
                          ],
                          selected: {_segment},
                          onSelectionChanged: (selection) {
                            setState(() => _segment = selection.first);
                          },
                        ),
                      ),
                      const SizedBox(height: AstryxTokens.space8),
                      if (_segment == 0)
                        EmptyState(
                          icon: Icons.bolt_outlined,
                          title: 'No compiled skills yet',
                          message:
                              'Complete a useful agent run first. Nous will be able to turn repeated work into a reviewable local skill.',
                          actionLabel: 'Start a task',
                          onAction: widget.onStartTask,
                        )
                      else
                        const EmptyState(
                          icon: Icons.public_rounded,
                          title: 'Community packs are not connected',
                          message:
                              'Community sync stays off until signed-pack verification and privacy controls are available.',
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

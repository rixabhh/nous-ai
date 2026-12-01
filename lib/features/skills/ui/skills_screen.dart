import 'package:flutter/material.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_page_header.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_surface.dart';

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
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppPageHeader(
                        title: 'Skills',
                        description:
                            'Save work you repeat, review every step, and run it again with less setup.',
                      ),
                      const SizedBox(height: AstryxTokens.space6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: 0,
                              icon: Icon(Icons.repeat_rounded),
                              label: Text('Saved'),
                            ),
                            ButtonSegment(
                              value: 1,
                              icon: Icon(Icons.public_outlined),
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
                      if (_segment == 0) ...[
                        AppSurface(
                          padding: const EdgeInsets.all(AstryxTokens.space6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.repeat_rounded,
                                size: 28,
                                color: context.astryx.textSecondary,
                              ),
                              const SizedBox(height: AstryxTokens.space4),
                              Text(
                                'No saved routines yet',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AstryxTokens.space2),
                              Text(
                                'Complete the same kind of task a few times. When Nous can make it repeatable, you will review the steps before anything is saved.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: context.astryx.textSecondary,
                                    ),
                              ),
                              const SizedBox(height: AstryxTokens.space5),
                              AppButton(
                                label: 'Start a request',
                                icon: Icons.arrow_forward_rounded,
                                onPressed: widget.onStartTask,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AstryxTokens.space8),
                        const AppSection(
                          title: 'How saved routines work',
                          child: AppSurface(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SkillStep(
                                  number: '1',
                                  title: 'Nous notices repeated work',
                                  detail:
                                      'Only successful, similar requests become candidates.',
                                ),
                                Divider(height: 1),
                                _SkillStep(
                                  number: '2',
                                  title: 'You review the steps',
                                  detail:
                                      'Nothing is saved until you approve what can run.',
                                ),
                                Divider(height: 1),
                                _SkillStep(
                                  number: '3',
                                  title: 'Replay with clear limits',
                                  detail:
                                      'Sensitive actions still stop for confirmation.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else
                        AppSurface(
                          padding: const EdgeInsets.all(AstryxTokens.space6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.public_outlined,
                                size: 28,
                                color: context.astryx.textSecondary,
                              ),
                              const SizedBox(height: AstryxTokens.space4),
                              Text(
                                'Community skills are not available yet',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AstryxTokens.space2),
                              Text(
                                'Sharing stays off until privacy checks, signatures, version checks, and clear permission reviews are complete.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: context.astryx.textSecondary,
                                    ),
                              ),
                            ],
                          ),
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

class _SkillStep extends StatelessWidget {
  const _SkillStep({
    required this.number,
    required this.title,
    required this.detail,
  });

  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AstryxTokens.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: context.astryx.interactive,
            foregroundColor: context.astryx.textSecondary,
            child: Text(number, style: Theme.of(context).textTheme.labelMedium),
          ),
          const SizedBox(width: AstryxTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AstryxTokens.space1),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

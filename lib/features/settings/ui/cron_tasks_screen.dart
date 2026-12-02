import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../agent/data/cron_task_store.dart';

class CronTasksScreen extends ConsumerWidget {
  const CronTasksScreen({super.key});

  Future<void> _addSchedule(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final instructionController = TextEditingController();
    var delayMinutes = 30.0;
    var repeatDaily = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New schedule',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  'Choose when Nous should surface an instruction or reminder.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space6),
                TextField(
                  controller: titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'Weekly planning reminder',
                  ),
                ),
                const SizedBox(height: AstryxTokens.space4),
                TextField(
                  controller: instructionController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'What should happen?',
                    hintText: 'Remind me to review this week’s priorities',
                  ),
                ),
                const SizedBox(height: AstryxTokens.space6),
                Text(
                  'First run in ${delayMinutes.toInt()} minutes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: delayMinutes,
                  min: 5,
                  max: 240,
                  divisions: 47,
                  label: '${delayMinutes.toInt()} minutes',
                  onChanged: (value) =>
                      setSheetState(() => delayMinutes = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Repeat every day'),
                  subtitle: const Text('Run again 24 hours after each trigger'),
                  value: repeatDaily,
                  onChanged: (value) =>
                      setSheetState(() => repeatDaily = value),
                ),
                const SizedBox(height: AstryxTokens.space5),
                AppButton(
                  label: 'Create schedule',
                  icon: Icons.add_rounded,
                  expanded: true,
                  onPressed: () async {
                    final title = titleController.text.trim();
                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Give the schedule a name.'),
                        ),
                      );
                      return;
                    }
                    final now = DateTime.now();
                    await ref
                        .read(cronTaskProvider.notifier)
                        .addTask(
                          CronTask(
                            id: 'task_${now.millisecondsSinceEpoch}',
                            title: title,
                            prompt: instructionController.text.trim().isEmpty
                                ? title
                                : instructionController.text.trim(),
                            type: repeatDaily
                                ? CronTaskType.recurring
                                : CronTaskType.oneShot,
                            nextRunAt: now.add(
                              Duration(minutes: delayMinutes.toInt()),
                            ),
                            recurringSchedule: repeatDaily ? 'daily' : null,
                            createdAt: now,
                          ),
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleController.dispose();
    instructionController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(cronTaskProvider);
    return AppSettingsPage(
      title: 'Schedules',
      description:
          'Create reminders and recurring instructions. Schedules currently run while Nous is open.',
      actions: [
        IconButton(
          tooltip: 'Add schedule',
          onPressed: () => _addSchedule(context, ref),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      children: [
        if (tasks.isEmpty)
          AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 28,
                  color: context.astryx.textSecondary,
                ),
                const SizedBox(height: AstryxTokens.space4),
                Text(
                  'Nothing scheduled',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  'Schedules can surface a reminder or instruction after a delay.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space6),
                AppButton(
                  label: 'Create a schedule',
                  icon: Icons.add_rounded,
                  onPressed: () => _addSchedule(context, ref),
                ),
              ],
            ),
          )
        else
          AppSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < tasks.length; index++) ...[
                  ListTile(
                    minTileHeight: 80,
                    contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    leading: Icon(
                      tasks[index].type == CronTaskType.recurring
                          ? Icons.repeat_rounded
                          : Icons.notifications_none_rounded,
                    ),
                    title: Text(tasks[index].title),
                    subtitle: Text(
                      '${tasks[index].prompt}\n${_when(tasks[index].nextRunAt)}${tasks[index].type == CronTaskType.recurring ? ' · repeats daily' : ''}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Schedule options',
                      onSelected: (value) async {
                        if (value == 'toggle') {
                          await ref
                              .read(cronTaskProvider.notifier)
                              .toggleTaskActive(
                                tasks[index].id,
                                !tasks[index].isActive,
                              );
                        } else if (value == 'delete') {
                          await ref
                              .read(cronTaskProvider.notifier)
                              .deleteTask(tasks[index].id);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(
                            tasks[index].isActive ? 'Pause' : 'Resume',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ),
                  if (index != tasks.length - 1)
                    Divider(
                      height: 1,
                      indent: 56,
                      color: context.astryx.border,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  String _when(DateTime time) {
    final local = time.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return 'Next: ${local.day}/${local.month} at $hour:$minute';
  }
}

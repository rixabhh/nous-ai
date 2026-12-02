import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/db/app_database.dart' show Persona;
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../conversations/application/conversations_controller.dart';
import 'persona_edit_dialog.dart';

class PersonaSwitcherRow extends ConsumerWidget {
  const PersonaSwitcherRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personas = ref.watch(personasProvider).valueOrNull ?? const [];
    final selectedId = ref.watch(selectedPersonaIdProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Instructions',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              TextButton(
                onPressed: () => PersonasSheet.show(context),
                child: const Text('Manage'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: personas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final persona = personas[index];
              return ChoiceChip(
                avatar: Icon(_personaIcon(persona), size: 18),
                label: Text(persona.name),
                selected: persona.id == selectedId,
                onSelected: (selected) {
                  if (!selected) return;
                  HapticFeedback.selectionClick();
                  ref.read(selectedPersonaIdProvider.notifier).state =
                      persona.id;
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class PersonasSheet extends ConsumerWidget {
  const PersonasSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const PersonasSheet(),
  );

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Persona persona,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete these instructions?'),
        content: Text('${persona.name} will be removed from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(personaActionsProvider).deletePersona(persona.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personas = ref.watch(personasProvider).valueOrNull ?? const [];
    final selectedId = ref.watch(selectedPersonaIdProvider);

    return FractionallySizedBox(
      heightFactor: 0.86,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Instructions',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AstryxTokens.space1),
                      Text(
                        'Choose how Nous should approach new work.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.astryx.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AstryxTokens.space6),
            Expanded(
              child: AppSurface(
                padding: EdgeInsets.zero,
                child: ListView.separated(
                  itemCount: personas.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 56,
                    color: context.astryx.border,
                  ),
                  itemBuilder: (context, index) {
                    final persona = personas[index];
                    final selected = persona.id == selectedId;
                    return ListTile(
                      minTileHeight: 76,
                      contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      leading: Icon(_personaIcon(persona)),
                      title: Text(persona.name),
                      subtitle: Text(
                        persona.systemPrompt,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: persona.isBuiltIn
                          ? Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.chevron_right_rounded,
                              color: selected
                                  ? context.astryx.textSuccess
                                  : context.astryx.textSecondary,
                            )
                          : PopupMenuButton<String>(
                              tooltip: 'Options for ${persona.name}',
                              onSelected: (value) {
                                if (value == 'edit') {
                                  PersonaEditDialog.show(
                                    context,
                                    persona: persona,
                                  );
                                } else if (value == 'delete') {
                                  _delete(context, ref, persona);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                      onTap: () {
                        ref.read(selectedPersonaIdProvider.notifier).state =
                            persona.id;
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AstryxTokens.space4),
            AppButton(
              label: 'Create instructions',
              icon: Icons.add_rounded,
              expanded: true,
              onPressed: () {
                Navigator.pop(context);
                PersonaEditDialog.show(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

IconData _personaIcon(Persona persona) => switch (persona.icon) {
  'code' => Icons.code_rounded,
  'magnifyingGlass' => Icons.search_rounded,
  _ => Icons.tune_rounded,
};

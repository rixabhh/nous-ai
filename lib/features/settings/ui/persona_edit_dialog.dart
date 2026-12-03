import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart' show Persona;
import '../../conversations/application/conversations_controller.dart';

class PersonaEditDialog extends ConsumerStatefulWidget {
  const PersonaEditDialog({super.key, this.persona});

  final Persona? persona;

  static Future<void> show(BuildContext context, {Persona? persona}) =>
      showDialog<void>(
        context: context,
        builder: (_) => PersonaEditDialog(persona: persona),
      );

  @override
  ConsumerState<PersonaEditDialog> createState() => _PersonaEditDialogState();
}

class _PersonaEditDialogState extends ConsumerState<PersonaEditDialog> {
  final _nameController = TextEditingController();
  final _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.persona?.name ?? '';
    _instructionsController.text = widget.persona?.systemPrompt ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final instructions = _instructionsController.text.trim();
    if (name.isEmpty || instructions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a name and instructions.')),
      );
      return;
    }
    await ref
        .read(personaActionsProvider)
        .save(
          id: widget.persona?.id,
          name: name,
          systemPrompt: instructions,
          icon: widget.persona?.icon ?? 'custom',
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.persona == null ? 'Create instructions' : 'Edit instructions',
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Research partner',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _instructionsController,
                minLines: 5,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Instructions',
                  hintText:
                      'Explain how Nous should approach work when these instructions are selected.',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

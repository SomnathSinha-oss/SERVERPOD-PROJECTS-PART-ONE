// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Result returned by [DeckFormDialog].
class DeckFormValues {
  const DeckFormValues({
    required this.title,
    this.description,
  });

  final String title;
  final String? description;
}

/// Modal dialog for creating or editing a flashcard deck.
class DeckFormDialog extends StatefulWidget {
  const DeckFormDialog({
    super.key,
    this.initialTitle,
    this.initialDescription,
    required this.isEditing,
  });

  final String? initialTitle;
  final String? initialDescription;
  final bool isEditing;

  static Future<DeckFormValues?> show(
    BuildContext context, {
    String? initialTitle,
    String? initialDescription,
  }) {
    return showDialog<DeckFormValues>(
      context: context,
      builder: (_) => DeckFormDialog(
        initialTitle: initialTitle,
        initialDescription: initialDescription,
        isEditing: initialTitle != null,
      ),
    );
  }

  @override
  State<DeckFormDialog> createState() => _DeckFormDialogState();
}

class _DeckFormDialogState extends State<DeckFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final desc = _descriptionController.text.trim();
    Navigator.of(context).pop(
      DeckFormValues(
        title: title,
        description: desc.isEmpty ? null : desc,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit Deck' : 'Create New Deck'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Deck Title',
                  hintText: 'e.g. Distributed Systems',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a deck title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                minLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Topics, scope, or study goals...',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isEditing ? 'Save Changes' : 'Create Deck'),
        ),
      ],
    );
  }
}

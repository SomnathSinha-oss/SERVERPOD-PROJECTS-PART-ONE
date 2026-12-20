// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Result returned by [FlashcardFormDialog].
class FlashcardFormValues {
  const FlashcardFormValues({
    required this.front,
    required this.back,
  });

  final String front;
  final String back;
}

/// Modal dialog for creating or editing a flashcard's front and back content.
class FlashcardFormDialog extends StatefulWidget {
  const FlashcardFormDialog({
    super.key,
    this.initialFront,
    this.initialBack,
    required this.isEditing,
  });

  final String? initialFront;
  final String? initialBack;
  final bool isEditing;

  static Future<FlashcardFormValues?> show(
    BuildContext context, {
    String? initialFront,
    String? initialBack,
  }) {
    return showDialog<FlashcardFormValues>(
      context: context,
      builder: (_) => FlashcardFormDialog(
        initialFront: initialFront,
        initialBack: initialBack,
        isEditing: initialFront != null,
      ),
    );
  }

  @override
  State<FlashcardFormDialog> createState() => _FlashcardFormDialogState();
}

class _FlashcardFormDialogState extends State<FlashcardFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _frontController;
  late final TextEditingController _backController;

  @override
  void initState() {
    super.initState();
    _frontController = TextEditingController(text: widget.initialFront ?? '');
    _backController = TextEditingController(text: widget.initialBack ?? '');
  }

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      FlashcardFormValues(
        front: _frontController.text.trim(),
        back: _backController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit Flashcard' : 'Add Flashcard'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _frontController,
                autofocus: true,
                maxLines: 4,
                minLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Front (Prompt / Question)',
                  hintText: 'Enter the question or concept to recall...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Front text cannot be empty.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _backController,
                maxLines: 5,
                minLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Back (Answer / Explanation)',
                  hintText: 'Enter the answer and key details...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Back text cannot be empty.';
                  }
                  return null;
                },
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
          child: Text(widget.isEditing ? 'Save Card' : 'Add Card'),
        ),
      ],
    );
  }
}
